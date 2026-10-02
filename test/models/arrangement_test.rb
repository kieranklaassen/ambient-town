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
end
