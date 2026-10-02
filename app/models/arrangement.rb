# A session saved to the owner's account: the score document the page plays,
# as the browser wrote it, the recipes of the sounds made in the app that it
# uses, and which recorded takes it uses. The server keeps all three as they
# are; of the takes it reads only the uid, which names a Take with the audio.
class Arrangement < ApplicationRecord
  NAME_LENGTH = 80

  belongs_to :user

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, length: { maximum: NAME_LENGTH },
                   uniqueness: { scope: :user_id, message: "is already the name of a saved session" }
  validate :score_must_be_a_document
  validate :made_must_be_a_list
  validate :takes_must_be_uploaded

  # A take is kept for as long as a saved session names it.
  after_commit -> { Take.prune(user) }, on: %i[ update destroy ]

  scope :latest_first, -> { order(updated_at: :desc, id: :desc) }
  # The lists never need the documents, which can run to megabytes.
  scope :summaries, -> { select(:id, :user_id, :name, :updated_at) }

  def summary
    { id: id, name: name, updated_at: updated_at.iso8601 }
  end

  def document
    summary.merge(score: score, made: made, takes: takes)
  end

  def take_uids
    takes.is_a?(Array) ? takes.filter_map { |take| take["uid"] if take.is_a?(Hash) } : []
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
end
