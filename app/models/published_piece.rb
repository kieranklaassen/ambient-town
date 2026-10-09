# A piece published to the public place: the text and the covers the page made for it, its
# file, which arrives in slices, each at its byte offset (DesktopBuild), and when it became
# public. What the file is, is the piece's kind: its audio as an MP3, which plays as it was
# rendered, or the piece itself as Ambient Town saves one, which the visitor's browser plays
# live. A playable piece may have audio beside it: a recording of it, an MP3 as an audio
# piece's is, for whoever would rather listen than play. That piece arrives as two files. A
# piece becomes public when the last byte of all it was announced with is counted and never
# before: every page and file that anyone may fetch finds a piece through `published`. The
# page names the piece with a uid of its own making, so that announcing twice makes one
# piece. The server alone names its address and its files.
class PublishedPiece < ApplicationRecord
  # What a piece's file is. A row says which, and a page from before there were two says
  # nothing, which is audio (the column's default).
  KINDS = %w[ audio playable ].freeze
  # A piece as Ambient Town saves one is a zip, and a zip begins with the header of its first
  # file: these four bytes.
  ZIP_HEAD = "PK\x03\x04".b.freeze

  # What one account can hold. A megabyte is 1,048,576 bytes here, as in the server's other
  # limits. Only what is published counts, and the piece that is announced takes its room
  # when it starts: an account has one unfinished publish at most, so nothing is left to
  # count when its last byte comes in. A piece's size is all of it: a playable piece with
  # audio beside it is counted as the two files together, against the account's room and
  # against the most one piece can be. The page reads these numbers from the server.
  PIECE_LIMIT = 20
  BYTE_LIMIT = 250.megabytes
  PIECE_BYTE_LIMIT = 60.megabytes
  PIECE_BYTE_FLOOR = 1.kilobyte
  LIMITS = { pieces: PIECE_LIMIT, bytes: BYTE_LIMIT, piece_bytes: PIECE_BYTE_LIMIT }.freeze
  # A piece's size as the database adds it up: its own file, and the audio beside it where
  # it has some (`size`).
  SIZE = Arel.sql("byte_size + COALESCE(audio_byte_size, 0)").freeze
  # One of the files a piece is sent as: where it is kept, how many bytes it was announced
  # with and how many of them have arrived, the column that counts those, and whether it is
  # to be an MP3 or a piece as Ambient Town saves one.
  SentFile = Data.define(:path, :size, :received, :counter, :mp3) do
    alias_method :mp3?, :mp3
  end
  # What counting a slice writes, for each of the two counts: the count itself and, in the
  # same update, the time of publishing where that makes the piece whole. A piece is whole
  # once a file's count is `:received` when that is all of that file and the other file is
  # all there. The database reads the other file's count as it stands when it writes this
  # one, so of two last slices, one of each file, the later one finds the piece whole
  # whichever it is. Each is written out whole, with no column's name put into it.
  COUNTED = {
    bytes_received: "bytes_received = :received, updated_at = :now, published_at = CASE WHEN " \
      ":received = byte_size AND audio_bytes_received = COALESCE(audio_byte_size, 0) THEN :now END",
    audio_bytes_received: "audio_bytes_received = :received, updated_at = :now, published_at = CASE WHEN " \
      ":received = audio_byte_size AND bytes_received = byte_size THEN :now END"
  }.freeze
  # An MP3 at 320 kbps, which is what the page sends: how long an audio piece of the largest
  # size is. A playable piece's size says nothing of its length.
  BYTES_A_SECOND = 40_000

  # A slice is held by the proxy in front and by the web server before it is written here, so
  # it is kept small: the machine the server runs on is shared.
  SLICE_LIMIT = 8.megabytes
  # How long an unfinished publish may go without a slice before it is removed. An hour, so
  # that a person who was cut off and comes back carries on from the bytes the server holds.
  ABANDONED_AFTER = 1.hour

  COVER_CONTENT_TYPE = "image/jpeg"
  # The small cover is the one the list shows, many to a page.
  SMALL_COVER_BYTE_LIMIT = 200.kilobytes
  # The wave is drawn from this many levels at most, each from 0 to 100.
  WAVE_LIMIT = 120

  # How many pieces a page of the public list holds.
  PER_PAGE = 24

  NAMELESS = "Publishing shows listeners your name, and your account has none yet. Give it one under Your name in Settings."
  NO_DISK_ROOM = "The server's disk has no room for a piece of that size. Try again later."

  # A piece's file is a plain file beside the databases, on the one volume the server keeps.
  # Tests keep theirs elsewhere.
  mattr_accessor :root, default: Rails.root.join("storage/published")
  # What a new piece has to leave free on that disk. The databases are on it too, and a full
  # disk stops them.
  mattr_accessor :headroom, default: 500.megabytes

  belongs_to :user
  # The cover as the panel draws it, and the same scene drawn small for the list.
  has_one_attached :cover
  has_one_attached :cover_small

  # The title and the tags are shown in a line each on pages anyone opens, squished as an
  # account's name is.
  normalizes :title, with: User::ONE_LINE
  # Tags that a form leaves out are no tags.
  normalizes :tags, with: ->(tags) { Array(tags).map { |tag| tag.is_a?(String) ? User::ONE_LINE.call(tag) : tag } }, apply_to_nil: true
  # A piece may be published with no description. A form writes each line break as two
  # characters, where the panel that holds the text to the limit counted one: a break is kept
  # as the one it was.
  normalizes :description, with: ->(description) { description.to_s.gsub("\r\n", "\n") }, apply_to_nil: true
  # A form writes each level as text. One that is no whole number is left as it came, to be refused.
  normalizes :wave, with: ->(wave) { Array(wave).map { |level| level.is_a?(String) ? Integer(level, 10, exception: false) || level : level } },
    apply_to_nil: true

  # The text is the one the Upload panel holds for both of its destinations, so it is kept to
  # the same limits here (Soundcloud).
  validates :uid, format: { with: SoundcloudUpload::UID, message: "is not a piece's id" }, uniqueness: { scope: :user_id }
  validates :kind, inclusion: { in: KINDS, message: "is audio or playable" }
  validates :title, presence: true, length: { maximum: Soundcloud::TITLE_LIMIT },
    format: { without: User::NOT_PLAIN, message: "must be one line of plain text" }
  validates :description, length: { maximum: Soundcloud::DESCRIPTION_LIMIT }
  validates :byte_size, numericality: { only_integer: true, greater_than_or_equal_to: PIECE_BYTE_FLOOR,
    message: "must be a whole number of bytes, #{PIECE_BYTE_FLOOR / 1.kilobyte} KB or more" }
  # A piece that names no size for audio beside it has none, as every piece had before a
  # playable piece could.
  validates :audio_byte_size, allow_nil: true, numericality: { only_integer: true, greater_than_or_equal_to: PIECE_BYTE_FLOOR,
    message: "must be a whole number of bytes, #{PIECE_BYTE_FLOOR / 1.kilobyte} KB or more" }
  validate :only_a_playable_piece_has_audio_beside_it
  # The length is the page's word, and is only shown: how long an audio piece plays, how long
  # a playable piece's loop is, and for a playable piece with audio beside it how long that
  # audio plays, since that is what a player is told. The server has nothing to measure any
  # of them with.
  validates :duration, numericality: { greater_than: 0, less_than: 2.hours.to_i,
    message: "must be a length in seconds, above zero and under two hours" }
  validate :tags_must_be_few_short_lines
  validate :wave_must_be_few_levels
  validate :covers_must_be_small_jpegs
  validate :account_must_have_a_name_and_room, on: :create

  before_create :choose_slug
  after_destroy_commit :remove_files

  scope :published, -> { where.not(published_at: nil) }
  scope :receiving, -> { where(published_at: nil) }
  # The pieces there is audio of: the audio pieces, and the playable ones with audio beside them.
  scope :with_audio, -> { where(kind: "audio").or(where.not(audio_byte_size: nil)) }
  # A total order: two pieces published in the same instant are still one before the other.
  scope :newest_first, -> { order(published_at: :desc, id: :desc) }

  class << self
    # The piece these values announce for this account. The same uid again is the same piece:
    # a publish that was cut off carries on from the bytes the server holds, and one that got
    # through has nothing left to send. A new piece takes the place of the account's
    # unfinished one, once it is known to be a piece the server can take: an announcement
    # that is refused changes nothing. All of it is one transaction, and SQLite lets one of
    # those write at a time, so two announcements of one account cannot both count the room
    # that only one of them fits in.
    def announce(user, attributes)
      remove_abandoned
      pieces = user.published_pieces

      transaction do
        pieces.find_by(uid: attributes[:uid].to_s) || pieces.new(attributes).tap do |piece|
          next unless piece.valid?

          pieces.receiving.destroy_all
          piece.save!(validate: false)
        end
      end
    end

    # What an account may hold and what it holds now, as its panel shows the two.
    def room_for(user)
      held = user.published_pieces.published

      { limits: LIMITS, used: { pieces: held.count, bytes: held.sum(SIZE) } }
    end

    # How many bytes the disk the pieces are on has free, or nil where that cannot be told.
    def free_bytes
      FileUtils.mkdir_p root
      report = IO.popen([ "df", "-Pk", root.to_s ], err: File::NULL, &:read)

      Integer(report.lines.last.split[3]) * 1024 if $?.success?
    rescue SystemCallError, ArgumentError, NoMethodError
      nil
    end

    private
      # A publish that was left half sent, by any account, would hold its bytes for good: a
      # page that was closed never sends again. Whoever announces next clears those away.
      def remove_abandoned
        transaction { receiving.where(updated_at: ..ABANDONED_AFTER.ago).destroy_all }
      end
  end

  # Why an announcement was refused, where the controller answers differently for it: the
  # account is out of room, by its count, its bytes or the size of the piece, or the disk is.
  def no_room?
    errors.of_kind?(:base, :no_room)
  end

  def disk_full?
    errors.of_kind?(:base, :disk_full)
  end

  def published?
    published_at.present?
  end

  def playable?
    kind == "playable"
  end

  # Whether it is a playable piece with audio beside it, which is a piece of two files.
  def audio_beside?
    audio_byte_size.present?
  end

  # Whether there is audio of it to play: an audio piece is its audio, and a playable piece
  # has some where a recording was published beside it.
  def audio?
    !playable? || audio_beside?
  end

  # How many bytes the piece is, the audio beside it included: what it takes of its
  # account's room and of the disk.
  def size
    byte_size + audio_byte_size.to_i
  end

  def status
    published? ? "published" : "receiving"
  end

  # The day it was published, in words. It is written here and not in the browser, so that
  # the page the server renders and the page the browser draws say the same day.
  def published_on
    published_at&.strftime("%-d %B %Y")
  end

  # What its account is shown of it. The controller adds its address.
  def summary
    { uid: uid, kind: kind, status: status, title: title, duration: duration, byte_size: byte_size, bytes_received: bytes_received,
      audio_byte_size: audio_byte_size, audio_bytes_received: audio_bytes_received,
      published_at: published_at&.iso8601, published_on: published_on }
  end

  # What anyone is shown of it: nothing that names the row, and nothing of its account but
  # the name, as it is now. An account from before there were names may have none. The
  # controller adds the addresses of its page, its file and the covers it has.
  def public_summary
    { slug: slug, kind: kind, title: title, by: user.name.presence, durationSec: duration, publishedOn: published_on, wave: wave,
      tags: tags, description: description }
  end

  # The piece's own file is named by the server alone: by whose it is and which piece, and
  # it ends as a file of its kind does.
  def path
    stored_as(playable? ? "ambient" : "mp3")
  end

  # Where its audio is: an audio piece's own file, and the MP3 beside a playable piece that
  # has one (`audio?`).
  def audio_path
    stored_as "mp3"
  end

  # Writes a slice where it belongs and counts it: a slice of the piece's own file, or with
  # `beside` one of the audio beside a playable piece. A slice is taken only where the
  # server's count of that file stands, so two pages sending the same piece cannot
  # interleave: the one that is out of step is refused, and the controller says where to
  # carry on from. A file that does not begin as it should, the piece's own as one of its
  # kind does and the audio beside it as an MP3, is found out on its first slice, and the
  # piece goes then, before the rest of it is sent: `destroyed?` says so. The slice that
  # leaves nothing of either file to come publishes the piece.
  def receive(slice, offset:, length:, beside: false)
    file = file_sent(beside: beside)
    return false unless !published? && length.between?(1, SLICE_LIMIT) && offset == file.received && offset + length <= file.size

    stage slice, file.path, offset, length

    if offset.zero? && !begins_as_it_should?(file)
      destroy
      # A piece that went while this slice was written has no row left to remove, and so runs
      # nothing that removes its files: the slice staged here would stay.
      remove_files
      false
    else
      count_received file, offset + length, on_top_of: offset
    end
  end

  # Whether that file up to this byte is in already, so that a slice sent twice is answered
  # as if it had just been written.
  def holds?(upto, beside: false)
    upto <= file_sent(beside: beside).received
  end

  # The piece's own file, or the audio beside it, as it stands now. A piece with no audio
  # beside it was announced with none, so no slice of such a file fits.
  def file_sent(beside: false)
    if beside
      SentFile.new(path: audio_path, size: audio_byte_size.to_i, received: audio_bytes_received, counter: :audio_bytes_received, mp3: true)
    else
      SentFile.new(path: path, size: byte_size, received: bytes_received, counter: :bytes_received, mp3: !playable?)
    end
  end

  private
    def stored_as(extension)
      root.join(user_id.to_s, "#{id}.#{extension}")
    end

    # Written where it belongs in the file, so that the same slice arriving twice lands on itself.
    def stage(slice, path, offset, length)
      FileUtils.mkdir_p path.dirname

      File.open(path, File::WRONLY | File::CREAT | File::BINARY) do |file|
        file.seek offset
        IO.copy_stream slice, file, length
      end
    end

    # An MP3 begins with an ID3 tag, or with a frame: a byte FF, then a byte whose top three
    # bits are set. A piece as Ambient Town saves one begins as a zip does. The server has
    # nothing to decode audio with and does not open a piece, so this is all it asks of the
    # bytes: enough to turn away a file of another kind.
    def begins_as_it_should?(file)
      head = File.binread(file.path, 4).to_s

      if file.mp3?
        head.start_with?("ID3") || (head.getbyte(0) == 0xFF && head.getbyte(1).to_i >= 0xE0)
      else
        head == ZIP_HEAD
      end
    end

    # Counted only on top of what was held when the slice was taken: of two requests carrying
    # the same slice, one counts it. The count that makes the piece whole and the time of
    # publishing are one update, so no piece is ever whole and not public. A piece that went
    # while its slice was being written, because another publish took its place, removed its
    # files as it went and the slice may have made one anew: that goes too, and the piece is
    # answered as gone.
    def count_received(file, received, on_top_of:)
      counted = self.class.receiving.where(id: id, file.counter => on_top_of)
        .update_all([ COUNTED.fetch(file.counter), { received: received, now: Time.current } ]) == 1

      reload
      counted
    rescue ActiveRecord::RecordNotFound
      remove_files
      raise
    end

    # Each piece removes its own files and no other, once its row is known to be gone: its
    # own file and the audio beside it, which for an audio piece are the one file. Nothing
    # here is ever removed by folder: an account's folder holds every piece it has published.
    def remove_files
      FileUtils.rm_f [ path, audio_path ]
    end

    # The title in plain letters, then six characters of chance: two pieces with one title
    # have two addresses, and a title with no plain letters in it has the six alone. It is
    # made once and looked for before it is used, and nothing but lower-case letters, digits
    # and single hyphens is ever in it, which is all the route takes.
    def choose_slug
      words = ActiveSupport::Inflector.transliterate(title).downcase.scan(/[a-z0-9]+/)

      self.slug = loop do
        slug = [ *words, SecureRandom.base36(6) ].join("-")
        break slug unless self.class.exists?(slug: slug)
      end
    end

    # Asked once the values themselves are in order, and one question at a time: each answer
    # is a sentence for the panel, with the numbers it turns on and what to do about it.
    def account_must_have_a_name_and_room
      return if errors.any?

      if user.name.blank?
        errors.add :base, NAMELESS
      elsif (sentence = no_room_because)
        errors.add :base, :no_room, message: sentence
      elsif disk_too_full?
        errors.add :base, :disk_full, message: NO_DISK_ROOM
      end
    end

    # Why the account cannot hold this piece, or nothing when it can.
    def no_room_because
      used = self.class.room_for(user)[:used]
      left = BYTE_LIMIT - used[:bytes]

      if size > PIECE_BYTE_LIMIT
        "This piece is #{megabytes(size)} MB, and a piece can be #{megabytes(PIECE_BYTE_LIMIT)} MB at most#{why_so_large}"
      elsif used[:pieces] >= PIECE_LIMIT
        "Your account has #{used[:pieces]} published pieces, and #{PIECE_LIMIT} is the most it can hold. Take one down to publish another."
      elsif size > left
        "This piece is #{megabytes(size)} MB, and your account has #{megabytes(left, :floor)} MB left of the " \
          "#{megabytes(BYTE_LIMIT)} MB it can hold. Take a piece down to make room for it."
      end
    end

    # How a piece over the limit came to its size, which goes by its kind: audio is as large as
    # it is long, so the limit is said as a length too, and a playable piece is as large as the
    # sound it carries, however long it plays, with the audio beside it where it has some.
    def why_so_large
      if audio_beside?
        ". Its recordings and audio files are what make it that large, with the audio published beside it."
      elsif playable?
        ". Its recordings and audio files are what make it that large."
      else
        ", which is about #{PIECE_BYTE_LIMIT / BYTES_A_SECOND / 60} minutes. Publish a shorter one."
      end
    end

    # A disk whose free space cannot be read is taken to have room: the limits above still hold.
    def disk_too_full?
      free = self.class.free_bytes

      free.present? && free < size + headroom
    end

    # A size as a sentence says it, to a tenth of a megabyte. What a piece takes is rounded up
    # and what is left is rounded down, so the two never read as a piece that would have fitted.
    def megabytes(bytes, rounded = :ceil)
      bytes.fdiv(1.megabyte).public_send(rounded, 1).to_s.delete_suffix(".0")
    end

    # An audio piece is its audio: there is nothing for more audio to stand beside.
    def only_a_playable_piece_has_audio_beside_it
      errors.add(:audio_byte_size, "is for a playable piece: an audio piece is its own audio") if audio_beside? && !playable?
    end

    def tags_must_be_few_short_lines
      if tags.size > Soundcloud::TAG_COUNT_LIMIT
        errors.add(:tags, "can be #{Soundcloud::TAG_COUNT_LIMIT} at most")
      elsif !tags.all? { |tag| tag.is_a?(String) && tag.length <= Soundcloud::TAG_LIMIT }
        errors.add(:tags, "can each be #{Soundcloud::TAG_LIMIT} characters at most")
      elsif tags.any? { |tag| tag.match?(User::NOT_PLAIN) }
        errors.add(:tags, "must each be one line of plain text")
      end
    end

    def wave_must_be_few_levels
      unless wave.size <= WAVE_LIMIT && wave.all? { |level| level.is_a?(Integer) && level.between?(0, 100) }
        errors.add(:wave, "must be at most #{WAVE_LIMIT} whole numbers from 0 to 100")
      end
    end

    # A JPEG by what Active Storage read of its first bytes, whatever the form called it.
    def covers_must_be_small_jpegs
      [ [ cover, "Cover", Soundcloud::COVER_BYTE_LIMIT ], [ cover_small, "Small cover", SMALL_COVER_BYTE_LIMIT ] ].each do |picture, name, limit|
        next unless picture.attached?

        errors.add(:base, "#{name} must be a JPEG") unless picture.content_type == COVER_CONTENT_TYPE
        errors.add(:base, "#{name} must be smaller than #{ActiveSupport::NumberHelper.number_to_human_size(limit)}") unless picture.byte_size < limit
      end
    end
end
