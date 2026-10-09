# An export kept in the account: a WAV or an MP3 the page rendered, sent here once it was
# written so that it is there on every machine that signs in, whichever one made it. The
# page announces the file with what it measured of it and sends it in slices, each at its
# byte offset, the way a published piece arrives (PublishedPiece). The slices are written
# to a plain file beside the databases, and when the last byte is in the file is handed to
# where an account's audio is kept (ObjectStore): from then on it is `kept`, and listed.
# The page names the export with a uid of its own making, so that announcing twice makes one.
class Export < ApplicationRecord
  UID = /\A[A-Za-z0-9_-]{8,64}\z/
  # What the page exports, under the names browsers give the two, and what a file of each is called.
  KINDS = { "audio/wav" => "wav", "audio/x-wav" => "wav", "audio/wave" => "wav", "audio/vnd.wave" => "wav",
            "audio/mpeg" => "mp3" }.freeze
  # A file's own name, as the page saved it: no path, nothing a header could not carry.
  NAME = /\A[^\/\\\p{Cc}]{1,120}\.(?:wav|mp3)\z/

  # What one account can hold. A megabyte is 1,048,576 bytes here, as in the server's other
  # limits. A file that is still arriving takes its room when it is announced. The longest
  # export the page writes is 64 minutes, which as a 24-bit WAV at 48 kHz is 1,055 MB.
  FILE_LIMIT = 100
  BYTE_LIMIT = 5.gigabytes
  FILE_BYTE_LIMIT = 1200.megabytes
  FILE_BYTE_FLOOR = 1.kilobyte
  LIMITS = { files: FILE_LIMIT, bytes: BYTE_LIMIT, file_bytes: FILE_BYTE_LIMIT }.freeze

  # A slice is held by the proxy in front and by the web server before it is written here, so
  # it is kept small: the machine the server runs on is shared.
  SLICE_LIMIT = 8.megabytes
  # How long an unfinished export may go without a slice before it is removed.
  ABANDONED_AFTER = 1.hour

  NO_DISK_ROOM = "The server's disk has no room for a file of that size. Try again later."

  # A file that is arriving is a plain file beside the databases, on the one volume the
  # server keeps. Tests keep theirs elsewhere.
  mattr_accessor :staging_root, default: Rails.root.join("storage/exports")
  # What an arriving file has to leave free on that disk. The databases are on it too, and a
  # full disk stops them.
  mattr_accessor :headroom, default: 500.megabytes

  belongs_to :user
  has_one_attached :audio, service: ObjectStore.for_attachment

  # Shown in a line each, squished as an account's name is. A file that names no piece has none.
  normalizes :name, with: User::ONE_LINE
  normalizes :piece, :made_on, with: ->(line) { User::ONE_LINE.call(line).presence }

  validates :uid, format: { with: UID, message: "is not an export's id" }, uniqueness: { scope: :user_id }
  validates :name, format: { with: NAME, message: "must be the name of a .wav or .mp3 file" }
  validates :content_type, inclusion: { in: KINDS.keys, message: "must be audio/wav or audio/mpeg" }
  validate :name_must_end_as_its_kind
  validates :byte_size, numericality: { only_integer: true, greater_than_or_equal_to: FILE_BYTE_FLOOR,
    message: "must be a whole number of bytes, #{FILE_BYTE_FLOOR / 1.kilobyte} KB or more" }
  # The length and the levels are the page's word, and are only shown.
  validates :duration, numericality: { greater_than: 0, less_than: 2.hours.to_i,
    message: "must be a length in seconds, above zero and under two hours" }
  validates :lufs, :peak, numericality: { greater_than: -200, less_than: 200, message: "must be a level in decibels" }, allow_nil: true
  validates :piece, :made_on, length: { maximum: 120 },
    format: { without: User::NOT_PLAIN, message: "must be one line of plain text" }, allow_nil: true
  validate :account_and_disk_must_have_room, on: :create

  after_destroy_commit :remove_staged_file

  scope :kept, -> { where.not(kept_at: nil) }
  scope :receiving, -> { where(kept_at: nil) }
  scope :newest_first, -> { order(kept_at: :desc, id: :desc) }

  class << self
    # The export these values announce for this account. The same uid again is the same
    # export: one that was cut off carries on from the bytes the server holds, one whose
    # last byte was counted and never handed on is handed on now, and one that got through
    # has nothing left to send. All of it is one transaction, and SQLite lets one of those
    # write at a time, so two announcements of one account cannot both count the room that
    # only one of them fits in.
    def announce(user, attributes)
      remove_abandoned
      exports = user.exports

      transaction { exports.find_by(uid: attributes[:uid].to_s) || exports.new(attributes).tap(&:save) }.tap(&:settle)
    rescue ActiveRecord::RecordNotUnique
      exports.find_by!(uid: attributes[:uid].to_s)
    end

    # What an account may hold and what it holds now, files that are still arriving included.
    def room_for(user)
      { limits: LIMITS, used: { files: user.exports.count, bytes: user.exports.sum(:byte_size) } }
    end

    # How many bytes the disk the arriving files are on has free, or nil where that cannot be told.
    def free_bytes
      FileUtils.mkdir_p staging_root
      report = IO.popen([ "df", "-Pk", staging_root.to_s ], err: File::NULL, &:read)

      Integer(report.lines.last.split[3]) * 1024 if $?.success?
    rescue SystemCallError, ArgumentError, NoMethodError
      nil
    end

    private
      # An export that was left half sent, by any account, would hold its bytes for good: a
      # page that was closed never sends again. Whoever announces next clears those away.
      def remove_abandoned
        transaction { receiving.where(updated_at: ..ABANDONED_AFTER.ago).destroy_all }
      end
  end

  # Why an announcement was refused, where the controller answers differently for it.
  def no_room?
    errors.of_kind?(:base, :no_room)
  end

  def disk_full?
    errors.of_kind?(:base, :disk_full)
  end

  def kept?
    kept_at.present?
  end

  def status
    kept? ? "kept" : "receiving"
  end

  # "wav" or "mp3": what the file is, and how its name ends.
  def kind
    KINDS[content_type]
  end

  # What its account is shown of it. The controller adds where its audio is asked for.
  def summary
    { uid: uid, name: name, format: kind, status: status, byte_size: byte_size, bytes_received: bytes_received,
      duration: duration, lufs: lufs, peak: peak, piece: piece, made_on: made_on, kept_at: kept_at&.iso8601 }
  end

  # The arriving file is named by the server alone: by whose it is and which export.
  def staged_path
    staging_root.join(user_id.to_s, "#{id}.#{kind}")
  end

  # Writes a slice where it belongs and counts it. A slice is taken only where the server's
  # count stands, so two pages sending the same export cannot interleave: the one that is
  # out of step is refused, and the controller says where to carry on from. A file that does
  # not begin as one of its kind does is found out on its first slice, and the export goes
  # then, before the rest of it is sent: `destroyed?` says so. The last slice hands the
  # file on to where it is kept.
  def receive(slice, offset:, length:)
    return false unless !kept? && length.between?(1, SLICE_LIMIT) && offset == bytes_received && offset + length <= byte_size

    stage slice, offset, length

    if offset.zero? && !begins_as_its_kind?
      destroy
      false
    else
      count_received(offset + length, on_top_of: offset).tap { |counted| settle if counted }
    end
  end

  # Whether the file up to this byte is in already, so that a slice sent twice is answered as
  # if it had just been written.
  def holds?(upto)
    upto <= bytes_received
  end

  # Hands a file whose last byte is in on to where it is kept, and from then on it is listed.
  # Where that fails (the store cannot be reached, the disk would not take the copy) the
  # export stays as it was with its file, and whatever asks next, a slice sent again or the
  # announcement, hands it on then. The bytes go first and the rows after, so no export is
  # ever listed whose audio is nowhere.
  def settle
    return unless persisted? && !kept? && bytes_received == byte_size

    key = ActiveStorage::Blob.generate_unique_secure_token
    blob = File.open(staged_path, "rb") do |file|
      ActiveStorage::Blob.create_and_upload!(key: key, io: file, filename: name, content_type: content_type,
        identify: false, service_name: ObjectStore.service)
    end

    kept = self.class.transaction do
      # Of two requests that both found the last byte in, one keeps the export.
      self.class.receiving.where(id: id).update_all(kept_at: Time.current, updated_at: Time.current) == 1 &&
        ActiveStorage::Attachment.create!(name: "audio", record: self, blob: blob)
    end

    kept ? remove_staged_file : blob.purge
    reload
  rescue StandardError
    # Nothing of a hand-over that failed is left behind: no row that says bytes are kept
    # which are not, and no bytes that no row names.
    ActiveStorage::Blob.where(key: key).where.missing(:attachments).each { |orphan| orphan.purge rescue orphan.destroy } if key
    raise
  end

  private
    # Written where it belongs in the file, so that the same slice arriving twice lands on itself.
    def stage(slice, offset, length)
      FileUtils.mkdir_p staged_path.dirname

      File.open(staged_path, File::WRONLY | File::CREAT | File::BINARY) do |file|
        file.seek offset
        IO.copy_stream slice, file, length
      end
    end

    # A WAV begins RIFF, a length, then WAVE. An MP3 begins with an ID3 tag, or with a frame:
    # a byte FF, then a byte whose top three bits are set. The server has nothing to decode
    # audio with, so this is all it asks of the bytes: enough to turn away a file of another kind.
    def begins_as_its_kind?
      head = File.binread(staged_path, 12).to_s

      if kind == "wav"
        head.start_with?("RIFF") && head.byteslice(8, 4) == "WAVE"
      else
        head.start_with?("ID3") || (head.getbyte(0) == 0xFF && head.getbyte(1).to_i >= 0xE0)
      end
    end

    # Counted only on top of what was held when the slice was taken: of two requests carrying
    # the same slice, one counts it. An export that went while its slice was being written
    # removed its file as it went and the slice may have made the file anew: that goes too,
    # and the export is answered as gone.
    def count_received(received, on_top_of:)
      counted = self.class.receiving.where(id: id, bytes_received: on_top_of)
        .update_all(bytes_received: received, updated_at: Time.current) == 1

      reload
      counted
    rescue ActiveRecord::RecordNotFound
      remove_staged_file
      raise
    end

    def remove_staged_file
      FileUtils.rm_f staged_path
    end

    def name_must_end_as_its_kind
      errors.add(:name, "must end in .#{kind}") if kind && errors.exclude?(:name) && !name.to_s.downcase.end_with?(".#{kind}")
    end

    # Asked once the values themselves are in order, and one question at a time: each answer
    # is a sentence for the panel, with the numbers it turns on and what to do about it.
    def account_and_disk_must_have_room
      return if errors.any?

      if (sentence = no_room_because)
        errors.add :base, :no_room, message: sentence
      elsif disk_too_full?
        errors.add :base, :disk_full, message: NO_DISK_ROOM
      end
    end

    # Why the account cannot hold this file, or nothing when it can.
    def no_room_because
      used = self.class.room_for(user)[:used]
      left = BYTE_LIMIT - used[:bytes]

      if byte_size > FILE_BYTE_LIMIT
        "This file is #{megabytes(byte_size)} MB, and an export kept in the account can be #{megabytes(FILE_BYTE_LIMIT)} MB at most."
      elsif used[:files] >= FILE_LIMIT
        "Your account keeps #{used[:files]} exports, and #{FILE_LIMIT} is the most it can hold. Delete one to keep another."
      elsif byte_size > left
        "This file is #{megabytes(byte_size)} MB, and your account has #{megabytes(left, :floor)} MB left of the " \
          "#{megabytes(BYTE_LIMIT)} MB of exports it can hold. Delete one to make room for it."
      end
    end

    # The file is on the disk while it arrives. Where the disk is also where it is kept, it
    # is there twice for the moment it is handed on. A disk whose free space cannot be read
    # is taken to have room: the limits above still hold.
    def disk_too_full?
      free = self.class.free_bytes

      free.present? && free < byte_size * (ObjectStore.service ? 1 : 2) + headroom
    end

    # A size as a sentence says it, to a tenth of a megabyte. What a file takes is rounded up
    # and what is left is rounded down, so the two never read as a file that would have fitted.
    def megabytes(bytes, rounded = :ceil)
      bytes.fdiv(1.megabyte).public_send(rounded, 1).to_s.delete_suffix(".0")
    end
end
