# An audio file a saved session's strokes use, kept in the account as it is so
# that the session sounds the same where neither the folder it came from nor
# this browser's library is at hand: a sound from a folder on a computer, or
# one of the library. An MP3 stays an MP3; the page that opens the session
# decodes it. The page names it by a hash of its bytes and keeps everything
# else about it (its name, what kind of file it is) with the session; the
# server keeps the bytes and hands them back as they came.
class SoundFile < ApplicationRecord
  # Half of a SHA-256 in hex, or, from a page its browser hands no hash, a checksum with the length.
  UID = /\A(?:[0-9a-f]{32}|crc-[0-9a-f]{8}-[0-9a-f]{1,12})\z/
  # A long field recording as a 24-bit WAV: ten minutes of stereo at 48 kHz is 173 MB.
  MAX_FILE_SIZE = 200.megabytes
  # How long an upload may wait for the save that names it.
  UNCLAIMED_FOR = 1.hour

  belongs_to :user
  has_one_attached :audio, service: ObjectStore.for_attachment

  validates :uid, format: { with: UID, message: "is not a sound file's id" }, uniqueness: { scope: :user_id }
  validate :audio_must_be_attached

  # The uid the page gives a file of these bytes where its browser hands it a hash
  # (`soundFileUid`): the first half of their SHA-256, in hex.
  def self.uid_of(path)
    Digest::SHA256.file(path).hexdigest.first(32)
  end

  # Uploaded a while ago and named by none of the account's saved sessions.
  def self.unclaimed_by(user)
    claimed = user.arrangements.pluck(:files).flatten.filter_map { |file| file["uid"] if file.is_a?(Hash) }
    where(user: user, created_at: ...UNCLAIMED_FOR.ago).where.not(uid: claimed)
  end

  # Which files are named is read inside the transaction that deletes, after a first look
  # outside it that asks whether there is anything to prune, as it is for takes (Take.prune).
  def self.prune(user)
    return unless unclaimed_by(user).exists?

    transaction { uncached { unclaimed_by(user).destroy_all } }
  end

  private
    def audio_must_be_attached
      unless audio.attached?
        errors.add(:audio, "must be attached")
        return
      end

      errors.add(:audio, "must not be empty") if audio.byte_size.zero?
      errors.add(:audio, "must be smaller than #{MAX_FILE_SIZE / 1.megabyte}MB") if audio.byte_size > MAX_FILE_SIZE
    end
end
