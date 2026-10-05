# A piece on its way to SoundCloud: the text and the cover the page made for it, its audio as it
# arrives in slices, and where the upload stands. The audio is staged in a plain file until
# SoundcloudUploadJob has sent it, once. The page names the upload with a uid of its own making,
# so that asking twice makes one upload.
class SoundcloudUpload < ApplicationRecord
  UID = /\A[A-Za-z0-9_-]{8,64}\z/
  # What the page exports, under the names browsers give the two, and what a file of each is called.
  AUDIO_FORMATS = { "audio/wav" => "wav", "audio/x-wav" => "wav", "audio/wave" => "wav", "audio/vnd.wave" => "wav",
                    "audio/mpeg" => "mp3" }.freeze
  COVER_CONTENT_TYPE = "image/jpeg"
  SHARINGS = %w[ private public ].freeze

  # On its way: the server is taking the audio in, or SoundCloud is.
  ACTIVE = %w[ receiving queued sending ].freeze
  # Over with no track that the server knows of.
  STOPPED = %w[ failed interrupted ].freeze

  # How long an upload may go unheard of before it is read as over. The page sends a slice
  # every few seconds. The job touches the record as the file goes out, so that a large file
  # on a slow line is not taken for silence.
  RECEIVING_SILENCE = 2.minutes
  SENDING_SILENCE = 30.minutes
  SIGN_OF_LIFE_EVERY = 30.seconds

  # How long the staged audio is kept to be sent again.
  KEPT_FOR = 1.day

  TRANSFER_STOPPED = "The transfer stopped before the server had the whole piece. Press Upload to send it again."
  CUT_OFF = "The upload was cut off. Look on SoundCloud for the track before sending it again."
  GAVE_WAY = "Another upload took its place."

  # Staged audio is a plain file beside the databases, on the one volume the server keeps.
  # Tests stage theirs elsewhere.
  mattr_accessor :staging_root, default: Rails.root.join("storage/soundcloud")

  belongs_to :user
  has_one_attached :cover

  # A piece may go up with no description, and SoundCloud is still sent the field. A form
  # writes each line break as two characters, where the panel that holds the text to the
  # limit counted one: a break is kept as the one it was.
  normalizes :description, with: ->(description) { description.to_s.gsub("\r\n", "\n") }, apply_to_nil: true

  validates :uid, format: { with: UID, message: "is not an upload's id" }, uniqueness: { scope: :user_id }
  validates :title, presence: true, length: { maximum: Soundcloud::TITLE_LIMIT }
  validates :description, length: { maximum: Soundcloud::DESCRIPTION_LIMIT }
  validates :sharing, inclusion: { in: SHARINGS, message: "must be private or public" }
  validates :byte_size, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: Soundcloud::BYTE_LIMIT,
    message: "must be a number of bytes up to #{Soundcloud::BYTE_LIMIT / 1.megabyte} MB" }
  validates :content_type, inclusion: { in: AUDIO_FORMATS.keys, message: "must be audio/wav or audio/mpeg" }
  validate :tags_must_be_few_and_short
  validate :cover_must_be_a_small_jpeg

  before_create :expect_cover, :remove_earlier_staged_audio
  after_destroy :remove_staged_audio

  class << self
    # The one the panel shows. Older tracks are on SoundCloud.
    def latest_for(user)
      where(user: user).order(:id).last
    end

    # One upload runs at a time per account.
    def active_for?(user)
      where(user: user, status: ACTIVE).any?(&:active?)
    end

    # An upload whose audio is still arriving has sent nothing to SoundCloud, so the next one
    # takes its place: the page that was sending it has let it go.
    def make_way_for_another(user)
      where(user: user, status: "receiving").update_all(status: "failed", error: GAVE_WAY, updated_at: Time.current)
    end

    # An account never holds more than one piece: a new upload takes the place of every earlier one's audio.
    def remove_staged_audio_of(user)
      FileUtils.rm_rf staging_root.join(user.id.to_s)
    end
  end

  # Where the upload stands now. What is stored is where it last got to: an upload that has
  # gone unheard of for too long is over, whatever is stored.
  def status
    if transfer_stopped?
      "failed"
    elsif cut_off?
      "interrupted"
    else
      super
    end
  end

  # Why it failed or was cut off, in a sentence.
  def error
    if transfer_stopped?
      TRANSFER_STOPPED
    elsif cut_off?
      CUT_OFF
    else
      super
    end
  end

  def active?
    status.in?(ACTIVE)
  end

  def stopped?
    status.in?(STOPPED)
  end

  # Whether it can be sent again without the page rendering the piece again. Never once
  # SoundCloud is known to have made the track: sending it again would make a second one.
  def can_retry?
    stopped? && urn.blank? && staged? && !expired?
  end

  # What the page shows of the upload.
  def summary
    { uid: uid, status: status, title: title, description: description, tags: tags, sharing: sharing,
      byte_size: byte_size, bytes_received: bytes_received, duration: duration, permalink_url: permalink_url,
      cover: cover_status, error: error, can_retry: can_retry?, username: username }
  end

  # The file is named by the server alone: by whose it is and which upload.
  def staged_path
    staging_root.join(user_id.to_s, "#{id}.#{AUDIO_FORMATS.fetch(content_type)}")
  end

  def remove_staged_audio
    FileUtils.rm_f staged_path
  end

  # Kept for a day to be sent again. After that the audio goes, and the piece is uploaded anew.
  def remove_expired_audio
    remove_staged_audio if stopped? && expired?
  end

  # Whether the server is still taking audio for it: a slice for an upload that is no longer
  # the account's latest has nowhere to go.
  def awaiting_audio?
    self[:status] == "receiving" && self.class.latest_for(user) == self
  end

  # Whether the audio up to this byte is in already, so that a slice sent twice is answered
  # as if it had been written.
  def holds?(upto)
    upto <= bytes_received
  end

  # Takes the slice of the audio that begins at this byte, and queues the upload for sending
  # once the last byte is in. Answers false to any slice but the next one. The bytes received
  # then say where to carry on from.
  def receive(slice, offset:, length:)
    return false unless awaiting_audio? && offset == bytes_received && offset + length <= byte_size

    stage slice, offset, length
    count_received(offset + length, on_top_of: offset).tap do |counted|
      SoundcloudUploadJob.perform_later(self) if counted && bytes_received == byte_size
    end
  end

  # Taken for sending by one job, in one update, so that no two jobs post the same track.
  # Either way the record then holds what is stored.
  def claim
    claimed = self.class.where(id: id, status: "queued").update_all(status: "sending", updated_at: Time.current) == 1

    reload
    claimed
  end

  # Whether a job has taken it and has not said how it ended.
  def claimed?
    self[:status] == "sending"
  end

  # A sign of life while the file goes out. This is asked for every few kilobytes.
  def keep_alive
    touch if updated_at <= SIGN_OF_LIFE_EVERY.ago
  end

  # SoundCloud made the track. Kept at once: the cover is still to be set.
  def made(track)
    update!(urn: track.urn, permalink_url: track.permalink_url)
  end

  # SoundCloud has the piece, so its audio is no longer needed here.
  def complete(cover_status)
    update!(status: "done", cover_status: cover_status, error: nil)
    remove_staged_audio
  end

  # No track was made, and the sentence says why.
  def fail_with(sentence)
    update!(status: "failed", error: sentence)
  end

  # It ended without a word on how. When SoundCloud is known to have made the track, the piece
  # is up, and all that may be missing is its cover. Otherwise nobody can say whether it did.
  def interrupt
    urn.present? ? complete(cover.attached? ? "skipped" : "none") : update!(status: "interrupted", error: CUT_OFF)
  end

  # Back in the queue with the text and the sharing the panel holds now. The staged audio and
  # the cover are the ones it was created with. Answers false when the text is over a limit.
  def send_again(attributes)
    update(attributes.merge(status: "queued", error: nil, updated_at: Time.current)).tap do |queued|
      SoundcloudUploadJob.perform_later(self) if queued
    end
  end

  private
    def transfer_stopped?
      self[:status] == "receiving" && silent_for?(RECEIVING_SILENCE)
    end

    def cut_off?
      self[:status].in?(%w[ queued sending ]) && silent_for?(SENDING_SILENCE)
    end

    def silent_for?(duration)
      updated_at.present? && updated_at <= duration.ago
    end

    # Whether the whole of the audio is on disk.
    def staged?
      File.size?(staged_path) == byte_size
    end

    def expired?
      created_at <= KEPT_FOR.ago
    end

    # Written where it belongs in the file, so that the same slice arriving twice lands on itself.
    def stage(slice, offset, length)
      FileUtils.mkdir_p staged_path.dirname

      File.open(staged_path, File::WRONLY | File::CREAT | File::BINARY) do |file|
        file.seek offset
        IO.copy_stream slice, file, length
      end
    end

    # Counted only on top of what was held when the slice was taken: of two requests carrying
    # the same slice, one counts it, and the last slice queues the upload once.
    def count_received(received, on_top_of:)
      counted = self.class.where(id: id, status: "receiving", bytes_received: on_top_of)
        .update_all(bytes_received: received, status: received == byte_size ? "queued" : "receiving", updated_at: Time.current) == 1

      reload
      counted
    end

    def expect_cover
      self.cover_status = "pending" if cover.attached?
    end

    def remove_earlier_staged_audio
      self.class.remove_staged_audio_of(user)
    end

    def tags_must_be_few_and_short
      if !tags.is_a?(Array) || tags.size > Soundcloud::TAG_COUNT_LIMIT
        errors.add(:tags, "can be #{Soundcloud::TAG_COUNT_LIMIT} at most")
      elsif !tags.all? { |tag| tag.is_a?(String) && tag.length <= Soundcloud::TAG_LIMIT }
        errors.add(:tags, "can each be #{Soundcloud::TAG_LIMIT} characters at most")
      end
    end

    def cover_must_be_a_small_jpeg
      return unless cover.attached?

      errors.add(:cover, "must be a JPEG") unless cover.content_type == COVER_CONTENT_TYPE
      errors.add(:cover, "must be smaller than #{Soundcloud::COVER_BYTE_LIMIT / 1.megabyte} MB") unless cover.byte_size < Soundcloud::COVER_BYTE_LIMIT
    end
end
