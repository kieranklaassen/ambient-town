# A session saved to the owner's account: the score document the page plays,
# as the browser wrote it, the recipes of the sounds made in the app that it
# uses, which recorded takes it uses, and which audio files. The server keeps
# all four as they are; of the takes and the files it reads only the uid,
# which names a Take or a SoundFile with the audio.
#
# It can be open in more than one place: two browsers, the desktop app. Each
# save counts up `lock_version`, and a save that says which count it started
# from is refused once another has gone in since (ArrangementsController#update).
class Arrangement < ApplicationRecord
  NAME_LENGTH = 80

  belongs_to :user

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, length: { maximum: NAME_LENGTH },
                   uniqueness: { scope: :user_id, message: "is already the name of a saved session" }
  validate :score_must_be_a_document
  validate :made_must_be_a_list
  validate :takes_must_be_uploaded
  validate :files_must_be_uploaded

  # A take and a sound file are kept for as long as a saved session names them.
  after_commit -> { Take.prune(user) }, on: %i[ update destroy ]
  after_commit -> { SoundFile.prune(user) }, on: %i[ update destroy ]

  scope :latest_first, -> { order(updated_at: :desc, id: :desc) }
  # The lists never need the documents, which can run to megabytes.
  scope :summaries, -> { select(:id, :user_id, :name, :updated_at, :lock_version) }

  # `revision` is what a device hands back with its next save.
  def summary
    { id: id, name: name, updated_at: updated_at.iso8601, revision: lock_version }
  end

  def document
    summary.merge(score: score, made: made, takes: takes, files: files)
  end

  def take_uids
    takes.is_a?(Array) ? takes.filter_map { |take| take["uid"] if take.is_a?(Hash) } : []
  end

  def file_uids
    files.is_a?(Array) ? files.filter_map { |file| file["uid"] if file.is_a?(Hash) } : []
  end

  private
    def score_must_be_a_document
      errors.add(:score, "must be an arrangement") unless score.is_a?(Hash) && score["tracks"].is_a?(Array)
    end

    def made_must_be_a_list
      errors.add(:made, "must be a list") unless made.is_a?(Array)
    end

    def takes_must_be_uploaded
      return errors.add(:takes, "must be a list") unless takes.is_a?(Array)
      return errors.add(:takes, "must each name a take") unless takes.all? { |take| take.is_a?(Hash) && take["uid"].is_a?(String) }

      missing = take_uids.uniq - user.takes.where(uid: take_uids).pluck(:uid)
      errors.add(:base, "The audio of #{missing.size} recorded #{'take'.pluralize(missing.size)} was not uploaded") if missing.any?
    end

    def files_must_be_uploaded
      return errors.add(:files, "must be a list") unless files.is_a?(Array)
      return errors.add(:files, "must each name a sound file") unless files.all? { |file| file.is_a?(Hash) && file["uid"].is_a?(String) }

      missing = file_uids.uniq - user.sound_files.where(uid: file_uids).pluck(:uid)
      errors.add(:base, "#{missing.size} audio #{'file'.pluralize(missing.size)} #{missing.size == 1 ? 'was' : 'were'} not uploaded") if missing.any?
    end
end
