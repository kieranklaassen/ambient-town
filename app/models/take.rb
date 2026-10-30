# The audio of a take recorded in the app, kept in the account so that a saved
# session that uses it sounds the same in another browser. The browser names
# it with a uid of its own making and keeps everything else about it (its
# name, its length) with the session; the server keeps the file.
class Take < ApplicationRecord
  # One recorded here has a UUID, which nobody can tell before it is sent, and so has every
  # take sent by a person a piece is shared with (Pieces::TakesController). One that came
  # in as an audio file a session carried has that file's uid (SoundFile::UID), with a
  # count after it for a second sound of the same audio.
  UUID = /\A[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}\z/
  UID = Regexp.union(UUID, /\A(?:[0-9a-f]{32}|crc-[0-9a-f]{8}-[0-9a-f]{1,12})(?:-[0-9]{1,4})?\z/)
  AUDIO_CONTENT_TYPES = %w[ audio/wav audio/x-wav audio/wave audio/vnd.wave ].freeze
  # 32-bit float, as it was recorded: a minute of stereo at 48 kHz is 23 MB.
  MAX_FILE_SIZE = 96.megabytes
  # How long an upload may wait for the save that names it.
  UNCLAIMED_FOR = 1.hour

  belongs_to :user
  has_one_attached :audio, service: ObjectStore.for_attachment

  validates :uid, format: { with: UID, message: "is not a take's id" }, uniqueness: { scope: :user_id }
  validate :audio_must_be_an_attached_wav

  # Uploaded a while ago and named by none of the account's saved sessions: the
  # session it was for was deleted, saved again without it, or never saved.
  def self.unclaimed_by(user)
    claimed = user.arrangements.pluck(:takes).flatten.filter_map { |take| take["uid"] if take.is_a?(Hash) }
    where(user: user, created_at: ...UNCLAIMED_FOR.ago).where.not(uid: claimed)
  end

  # Which takes are named is read inside the transaction that deletes, and the database
  # gives that to one writer at a time: a save beside it has gone in before the look, and
  # its takes are kept, or looks for its takes after the delete.
  #
  # Nearly every prune finds nothing, so a first look outside the transaction asks whether
  # there is anything at all: a save that leaves nothing to prune asks for no lock once it
  # is in, and waits for no other writer. The look inside is asked of the database again:
  # answered from the first one, it would be a look from before the transaction began.
  def self.prune(user)
    return unless unclaimed_by(user).exists?

    transaction { uncached { unclaimed_by(user).destroy_all } }
  end

  private
    def audio_must_be_an_attached_wav
      unless audio.attached?
        errors.add(:audio, "must be attached")
        return
      end

      errors.add(:audio, "must be a WAV file") unless AUDIO_CONTENT_TYPES.include?(audio.content_type)
      # An empty file is taken for whatever it is said to be.
      errors.add(:audio, "must not be empty") if audio.byte_size.zero?
      errors.add(:audio, "must be smaller than #{MAX_FILE_SIZE / 1.megabyte}MB") if audio.byte_size > MAX_FILE_SIZE
    end
end
