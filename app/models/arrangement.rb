# A session saved to the owner's account: the score document the page plays,
# as the browser wrote it, and the recipes of the sounds made in the app that
# it uses. The server keeps both as they are and reads neither.
class Arrangement < ApplicationRecord
  NAME_LENGTH = 80

  belongs_to :user

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, length: { maximum: NAME_LENGTH },
                   uniqueness: { scope: :user_id, message: "is already the name of a saved session" }
  validate :score_must_be_a_document
  validate :made_must_be_a_list

  scope :latest_first, -> { order(updated_at: :desc, id: :desc) }
  # The lists never need the documents, which can run to megabytes.
  scope :summaries, -> { select(:id, :user_id, :name, :updated_at) }

  def summary
    { id: id, name: name, updated_at: updated_at.iso8601 }
  end

  def document
    summary.merge(score: score, made: made)
  end

  private
    def score_must_be_a_document
      errors.add(:score, "must be an arrangement") unless score.is_a?(Hash) && score["tracks"].is_a?(Array)
    end

    def made_must_be_a_list
      errors.add(:made, "must be a list") unless made.is_a?(Array)
    end
end
