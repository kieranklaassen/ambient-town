# A session saved to the owner's account: the score document the page plays,
# as the browser wrote it, the recipes of the sounds made in the app that it
# uses, which recorded takes it uses, and which audio files. The server keeps
# all four as they are; of the takes and the files it reads only the uid,
# which names a Take or a SoundFile with the audio.
#
# It can be open in more than one place: two browsers, the desktop app. Each
# save counts up `lock_version`, and a save that says which count it started
# from is refused once another has gone in since (ArrangementsController#update).
#
# Its owner can share it with other people (PieceShare), who open it and save
# it too. There is still one copy: the row says who made its last save, and
# which save was the last its owner made.
class Arrangement < ApplicationRecord
  NAME_LENGTH = 80

  belongs_to :user
  belongs_to :saver, class_name: "User", foreign_key: :saved_by_id, optional: true
  # Every share that names this id. The ones that give access are `shares`.
  has_many :piece_shares

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, length: { maximum: NAME_LENGTH },
                   uniqueness: { scope: :user_id, message: "is already the name of a saved session" }
  validate :score_must_be_a_document
  validate :made_must_be_a_list
  validate :takes_must_be_uploaded
  validate :files_must_be_uploaded

  # Inside the delete's own transaction: a piece that could not be deleted keeps its shares.
  before_destroy -> { piece_shares.live.each(&:end!) }

  # A take and a sound file are kept for as long as a saved session names them.
  after_commit -> { Take.prune(user) }, on: %i[ update destroy ]
  after_commit -> { SoundFile.prune(user) }, on: %i[ update destroy ]

  scope :latest_first, -> { order(updated_at: :desc, id: :desc) }
  # The lists never need the documents, which can run to megabytes.
  scope :summaries, -> { select(:id, :user_id, :name, :updated_at, :lock_version, :saved_by_id, :saved_by_revision, :own_revision) }
  # Other people's pieces that the account may open and save.
  scope :shared_with, ->(user) { where(id: PieceShare.standing.of(user).select(:arrangement_id)) }

  # `revision` is what a device hands back with its next save.
  def summary
    { id: id, name: name, updated_at: updated_at.iso8601, revision: lock_version }
  end

  def document
    summary.merge(score: score, made: made, takes: takes, files: files)
  end

  # The shares that give access to this piece, and the one that gives it to an account.
  def shares
    PieceShare.standing.where(arrangement_id: id)
  end

  def share_of(user)
    shares.of(user).first
  end

  # Saves what was changed as this person's save. The row keeps who made the save and which
  # one it is; and the last save its owner made, which a save by anyone else leaves where it
  # was. A save that changes nothing counts as none, and is nobody's.
  def save_by(person)
    if has_changes_to_save?
      made = new_record? ? 0 : lock_version + 1

      if person.id == user_id
        self.own_revision = made
      elsif !last_save_known?
        self.own_revision = lock_version
      end
      self.saver, self.saved_by_revision = person, made
    end

    save
  end

  # Who made the last save, as an account is told it: names are not one person's alone, so
  # the answer says whether it was the account that asks. Nil where the last save did not
  # say, which a page takes for the owner's own. A save whose account is gone has no name
  # left to give, and was not the owner's, whose pieces go with them: it is answered as
  # someone else's, so that the owner's page asks before it opens it.
  def saved_by(asking)
    { name: saver&.name, you: saver == asking } if last_save_known?
  end

  # The last save the owner made. A build from before pieces were shared goes by the revision
  # in its list to open a newer save by itself, so this is the one it is shown there.
  def owners_revision
    last_save_known? ? own_revision : lock_version
  end

  # A copy of the last save as a piece of this person's own, and the names of the sounds it
  # was made without. No audio travels for it: for each take and audio file the piece names,
  # the person's account is given a row of its own on the file the owner's account keeps,
  # and the file stays for as long as either row does. A sound whose audio the owner's
  # account no longer has is left out, and is silent in the copy.
  #
  # The piece, the audio and the names of the person's pieces are read inside the transaction
  # that writes, which the database gives to one writer at a time: so no save, delete or
  # prune comes between the look and the rows, and a copy is made whole or not at all.
  def copy_for(person)
    tries ||= 0
    transaction do
      reload
      kept_takes, lost_takes = takes.partition { |take| hand_on user.takes, person.takes, take["uid"] }
      kept_files, lost_files = files.partition { |file| hand_on user.sound_files, person.sound_files, file["uid"] }

      copy = person.arrangements.new(name: name_free_for(person), score: score, made: made, takes: kept_takes, files: kept_files)
      raise ActiveRecord::RecordInvalid, copy unless copy.save_by(person)

      [ copy, (lost_takes + lost_files).map { |sound| sound["name"].to_s } ]
    end
  rescue ActiveRecord::RecordNotUnique
    # Where another save took the name after all, the table's index refused this one: made again, the copy takes the next.
    retry if (tries += 1) < 3
    raise
  end

  def take_uids
    takes.is_a?(Array) ? takes.filter_map { |take| take["uid"] if take.is_a?(Hash) } : []
  end

  def file_uids
    files.is_a?(Array) ? files.filter_map { |file| file["uid"] if file.is_a?(Hash) } : []
  end

  private
    # Whether the person's account has this audio, once it is given what the owner's has of it.
    def hand_on(from, to, uid)
      return true if to.exists?(uid: uid)

      held = from.find_by(uid: uid)
      held&.audio&.attached? && to.new(uid: uid).tap { |row| row.audio.attach(held.audio.blob) }.save!
    end

    # The piece's name where the person has no piece of that name. Where they have, the name
    # with the first count after it that is free ("Dusk 2", then "Dusk 3"), cut to make room
    # for the count.
    def name_free_for(person)
      taken = person.arrangements.pluck(:name)
      return name unless taken.include?(name)

      (2..).each do |count|
        counted = "#{name.first(NAME_LENGTH - " #{count}".length).rstrip} #{count}"
        return counted unless taken.include?(counted)
      end
    end

    # Whether the last save said who made it. One that did not went in under a build from
    # before pieces were shared, which takes a save of a piece from its owner alone: so it
    # was the owner's.
    def last_save_known?
      saved_by_revision == lock_version
    end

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
