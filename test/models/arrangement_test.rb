require "test_helper"

class ArrangementTest < ActiveSupport::TestCase
  SCORE = { "id" => "ambient-live", "tracks" => [], "groups" => [ { "id" => "clips" } ] }.freeze
  TAKE_UID = "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11".freeze
  OTHER_TAKE_UID = "7c1d2a90-33aa-4b1e-8d6f-5a4e1b2c3d4e".freeze
  THIRD_TAKE_UID = "3e2f1a0b-9c8d-4e7f-a6b5-c4d3e2f1a0b9".freeze
  FILE_UID = "9f86d081884c7d659a2feaa0c55ad015".freeze
  OTHER_FILE_UID = "2c26b46b68ffc68ff99b453c1d304134".freeze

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

  test "a save whose account has since gone is someone else's with no name, to the owner and to anyone else: it is not one that did not say" do
    arrangement = @user.arrangements.new(name: "Dusk", score: SCORE)
    arrangement.save_by(@user)
    arrangement.assign_attributes(score: SCORE.merge("bpm" => 90))
    arrangement.save_by(users(:other))
    third = User.create!(email_address: "third@example.com", name: "Third", password: "a long password")

    users(:other).destroy!

    listed = Arrangement.summaries.find(arrangement.id)
    assert_equal({ name: nil, you: false }, listed.saved_by(@user))
    assert_equal({ name: nil, you: false }, listed.saved_by(third))
    assert_equal [ 0, 1 ], [ listed.owners_revision, listed.lock_version ]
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

  test "a copy for another person is a piece of theirs with the same score and lists, and its audio is theirs on the files the owner's account keeps" do
    take, file = keep_take(TAKE_UID), keep_file(FILE_UID)
    made = [ { "sampleId" => 2_000_000_000, "notes" => [ { "note" => 60, "gain" => nil } ] } ]
    piece = @user.arrangements.create!(name: "Dusk", score: SCORE, made: made, takes: [ take_named(TAKE_UID) ], files: [ file_named(FILE_UID) ])
    friend = users(:other)

    copy, left_out = assert_no_difference -> { ActiveStorage::Blob.count } do
      piece.copy_for(friend)
    end

    assert_equal [ copy ], friend.arrangements.to_a
    assert_not_equal piece, copy
    assert_equal [ "Dusk", SCORE, made, [ take_named(TAKE_UID) ], [ file_named(FILE_UID) ] ], copy.reload.then { |kept| [ kept.name, kept.score, kept.made, kept.takes, kept.files ] }
    assert_equal [], left_out
    assert_equal take.audio.blob, friend.takes.sole.audio.blob
    assert_equal file.audio.blob, friend.sound_files.sole.audio.blob
    assert_equal [ TAKE_UID, FILE_UID ], [ friend.takes.sole.uid, friend.sound_files.sole.uid ]
    assert_equal({ name: "Robin", you: true }, copy.saved_by(friend))
  end

  test "a copy for the piece's owner uses the audio they have" do
    keep_take(TAKE_UID)
    keep_file(FILE_UID)
    piece = @user.arrangements.create!(name: "Dusk", score: SCORE, takes: [ take_named(TAKE_UID) ], files: [ file_named(FILE_UID) ])

    copy, left_out = assert_no_difference [ -> { Take.count }, -> { SoundFile.count }, -> { ActiveStorage::Attachment.count } ] do
      piece.copy_for(@user)
    end

    assert_equal [ piece, copy ], @user.arrangements.order(:id).to_a
    assert_equal [ [ TAKE_UID ], [ FILE_UID ], [] ], [ copy.take_uids, copy.file_uids, left_out ]
  end

  test "a copy has the piece's name where the person has no piece of that name, and else the name counted on" do
    keep_take(TAKE_UID)
    piece = @user.arrangements.create!(name: "Dusk", score: SCORE, takes: [ take_named(TAKE_UID) ])
    friend = users(:other)

    assert_equal [ "Dusk", "Dusk 2", "Dusk 3" ], 3.times.map { piece.copy_for(friend).first.name }
    assert_equal [ "Dusk 2", "Dusk 3" ], 2.times.map { piece.copy_for(@user).first.name }
    # The audio went with the first copy, and the later ones use it.
    assert_equal 1, friend.takes.count
  end

  test "a counted name is cut to fit, and still names a piece" do
    long = @user.arrangements.create!(name: "a" * 80, score: SCORE)
    spaced = @user.arrangements.create!(name: "#{'b' * 77} cc", score: SCORE)

    assert_equal "#{'a' * 78} 2", long.copy_for(@user).first.name
    assert_equal "#{'a' * 78} 3", long.copy_for(@user).first.name
    # Cut where the name has a space, the count follows the word before it.
    assert_equal "#{'b' * 77} 2", spaced.copy_for(@user).first.name
    assert_equal 5, @user.arrangements.count
  end

  test "a copy leaves out the sounds whose audio the owner's account no longer has, and names them" do
    [ TAKE_UID, OTHER_TAKE_UID, THIRD_TAKE_UID ].each { |uid| keep_take(uid) }
    [ FILE_UID, OTHER_FILE_UID ].each { |uid| keep_file(uid) }
    piece = @user.arrangements.create!(name: "Dusk", score: SCORE,
      takes: [ take_named(TAKE_UID, "Take 1"), take_named(OTHER_TAKE_UID, "Take 2"), take_named(THIRD_TAKE_UID, "Take 3") ],
      files: [ file_named(OTHER_FILE_UID, "Kick.wav"), file_named(FILE_UID, "Rain.mp3") ])
    @user.takes.find_by!(uid: OTHER_TAKE_UID).destroy!
    @user.sound_files.find_by!(uid: OTHER_FILE_UID).destroy!
    # The row is there, and the audio it was for is not.
    @user.takes.find_by!(uid: THIRD_TAKE_UID).audio.purge

    copy, left_out = piece.copy_for(users(:other))

    assert_equal [ "Take 2", "Take 3", "Kick.wav" ], left_out
    assert_equal [ [ take_named(TAKE_UID, "Take 1") ], [ file_named(FILE_UID, "Rain.mp3") ], SCORE ], copy.reload.then { |kept| [ kept.takes, kept.files, kept.score ] }
    assert_equal [ [ TAKE_UID ], [ FILE_UID ] ], [ users(:other).takes.pluck(:uid), users(:other).sound_files.pluck(:uid) ]
  end

  private
    def keep_take(uid, user: @user)
      user.takes.new(uid: uid).tap do |take|
        take.audio.attach(io: file_fixture("tone.wav").open, filename: "#{uid}.wav", content_type: "audio/wav")
      end.tap(&:save!)
    end

    def keep_file(uid, user: @user)
      user.sound_files.new(uid: uid).tap { |file| file.audio.attach(io: file_fixture("tone.wav").open, filename: uid) }.tap(&:save!)
    end

    # A take and a file as the page lists them with a saved session; the server reads the uid, and the name for a copy.
    def take_named(uid, name = "Take 1")
      { "sampleId" => 3_000_000_001, "uid" => uid, "name" => name, "durationSec" => 1.0 }
    end

    def file_named(uid, name = "Rain.mp3")
      { "sampleId" => -1, "uid" => uid, "name" => name, "file" => "audio/files/#{uid}.mp3", "type" => "audio/mpeg" }
    end
end

# A copy that fails halfway is taken back by its own transaction, which a test that runs
# inside one transaction would not show. So this writes for real, and takes what it wrote
# away again.
class ArrangementCopyForRealTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  teardown do
    Arrangement.delete_all
    Take.destroy_all
    SoundFile.destroy_all
    ActiveStorage::Blob.find_each(&:purge)
  end

  test "a copy whose piece could not be written leaves none of its audio in the person's account" do
    owner, friend = users(:owner), users(:other)
    owner.takes.new(uid: ArrangementTest::TAKE_UID).tap do |take|
      take.audio.attach(io: file_fixture("tone.wav").open, filename: "take.wav", content_type: "audio/wav")
    end.save!
    owner.sound_files.new(uid: ArrangementTest::FILE_UID).tap { |file| file.audio.attach(io: file_fixture("tone.wav").open, filename: "file") }.save!
    piece = owner.arrangements.create!(name: "Dusk", score: ArrangementTest::SCORE,
      takes: [ { "uid" => ArrangementTest::TAKE_UID, "name" => "Take 1" } ], files: [ { "uid" => ArrangementTest::FILE_UID, "name" => "Rain.mp3" } ])

    while_no_piece_can_be_written do
      assert_raises(ActiveRecord::StatementInvalid) { piece.copy_for(friend) }
    end

    assert_equal [ 0, 0, 0 ], [ friend.takes.count, friend.sound_files.count, friend.arrangements.count ]
    assert_equal 2, ActiveStorage::Attachment.count
  end

  private
    # The table refuses every new row, as it would with the disk full: what was written before it stands to be taken back.
    def while_no_piece_can_be_written
      ActiveRecord::Base.connection.execute "CREATE TEMP TRIGGER no_new_piece BEFORE INSERT ON arrangements BEGIN SELECT RAISE(ABORT, 'no piece can be written'); END"
      yield
    ensure
      ActiveRecord::Base.connection.execute "DROP TRIGGER no_new_piece"
    end
end
