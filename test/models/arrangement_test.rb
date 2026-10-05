require "test_helper"

class ArrangementTest < ActiveSupport::TestCase
  SCORE = { "id" => "ambient-live", "tracks" => [], "groups" => [ { "id" => "clips" } ] }.freeze

  setup { @user = users(:owner) }

  test "keeps the score and the made sounds as they were given" do
    made = [ { "sampleId" => 2_000_000_000, "notes" => [ { "note" => 60, "gain" => nil } ] } ]
    arrangement = @user.arrangements.create!(name: "Dusk", score: SCORE, made: made)

    assert_equal SCORE, arrangement.reload.score
    assert_equal made, arrangement.made
  end

  test "squishes the name" do
    assert_equal "Low tide", @user.arrangements.create!(name: "  Low   tide ", score: SCORE).name
  end

  test "needs a name, and one of a sensible length" do
    assert_not @user.arrangements.new(name: " ", score: SCORE).valid?
    assert_not @user.arrangements.new(name: "a" * 81, score: SCORE).valid?
  end

  test "a name is used once per account" do
    @user.arrangements.create!(name: "Dusk", score: SCORE)

    again = @user.arrangements.new(name: "Dusk", score: SCORE)
    assert_not again.valid?
    assert_equal [ "Name is already the name of a saved session" ], again.errors.full_messages
    assert users(:other).arrangements.new(name: "Dusk", score: SCORE).valid?
  end

  test "refuses what is not a score" do
    assert_not @user.arrangements.new(name: "Dusk", score: [ 1, 2 ]).valid?
    assert_not @user.arrangements.new(name: "Dusk", score: { "tracks" => "none" }).valid?
    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, made: "none").valid?
  end

  test "lists the latest saved first, without loading the scores" do
    older = @user.arrangements.create!(name: "Older", score: SCORE)
    newer = @user.arrangements.create!(name: "Newer", score: SCORE)
    older.update_columns(updated_at: 1.hour.ago)

    listed = @user.arrangements.summaries.latest_first
    assert_equal [ newer, older ], listed.to_a
    assert_raises(ActiveModel::MissingAttributeError) { listed.first.score }
  end

  test "goes with its account" do
    @user.arrangements.create!(name: "Dusk", score: SCORE)

    assert_difference -> { Arrangement.count }, -1 do
      @user.destroy!
    end
  end

  test "a save says who made it, to the one who made it and to anyone else" do
    arrangement = @user.arrangements.new(name: "Dusk", score: SCORE)

    assert arrangement.save_by(@user)
    assert_equal({ name: "Sam", you: true }, arrangement.saved_by(@user))
    assert_equal({ name: "Sam", you: false }, arrangement.saved_by(users(:other)))

    arrangement.assign_attributes(score: SCORE.merge("bpm" => 90))
    assert arrangement.save_by(users(:other))
    assert_equal({ name: "Robin", you: false }, arrangement.reload.saved_by(@user))
    assert_equal({ name: "Robin", you: true }, arrangement.saved_by(users(:other)))
  end

  test "a save with nothing changed is no save, and leaves the one who made the last" do
    arrangement = @user.arrangements.new(name: "Dusk", score: SCORE)
    arrangement.save_by(@user)

    arrangement.assign_attributes(score: SCORE)
    assert arrangement.save_by(users(:other))

    assert_equal 0, arrangement.reload.lock_version
    assert_equal({ name: "Sam", you: true }, arrangement.saved_by(@user))
  end

  test "a save that does not say who made it, as an earlier build's, leaves the saver unknown and not the one before" do
    arrangement = @user.arrangements.new(name: "Dusk", score: SCORE)
    arrangement.save_by(@user)

    arrangement.update!(score: SCORE.merge("bpm" => 90))

    assert_nil arrangement.reload.saved_by(@user)
    assert_nil arrangement.saved_by(users(:other))
  end

  test "a save that does not say who made it counts as the owner's own: an earlier build takes a save from nobody else" do
    arrangement = @user.arrangements.new(name: "Dusk", score: SCORE)
    arrangement.save_by(@user)
    arrangement.assign_attributes(score: SCORE.merge("bpm" => 90))
    arrangement.save_by(users(:other))
    assert_equal [ 0, 1 ], [ arrangement.owners_revision, arrangement.lock_version ]

    # The site went back to the earlier build for a while, and the owner saved there.
    arrangement.update!(score: SCORE.merge("bpm" => 100))
    assert_equal [ 2, 2 ], [ arrangement.reload.owners_revision, arrangement.lock_version ]

    arrangement.assign_attributes(score: SCORE.merge("bpm" => 110))
    arrangement.save_by(users(:other))
    assert_equal [ 2, 3 ], [ arrangement.reload.owners_revision, arrangement.lock_version ]
  end

  test "a piece that goes ends its shares, and one that could not be deleted keeps them" do
    arrangement = @user.arrangements.create!(name: "Dusk", score: SCORE)
    opened = PieceShare.share(arrangement, "other@example.com")
    opened.open_by(users(:other))
    PieceShare.share(arrangement, "nobody@example.com")

    # Loaded before a save went in: the delete is refused, and takes nothing with it.
    loaded_before = Arrangement.find(arrangement.id)
    arrangement.update!(score: SCORE.merge("bpm" => 90))
    assert_raises(ActiveRecord::StaleObjectError) { loaded_before.destroy! }
    assert_equal 2, arrangement.shares.count

    arrangement.destroy!

    assert_equal [ opened ], PieceShare.all.to_a
    assert opened.reload.ended_at
  end
end
