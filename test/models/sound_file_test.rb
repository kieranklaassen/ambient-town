require "test_helper"

class SoundFileTest < ActiveSupport::TestCase
  SCORE = { "id" => "ambient-live", "tracks" => [] }.freeze
  UID = "9f86d081884c7d659a2feaa0c55ad015".freeze
  OTHER_UID = "2c26b46b68ffc68ff99b453c1d304134".freeze

  setup { @user = users(:owner) }

  test "keeps a file as it came, under the uid the page gave it" do
    file = upload(UID)

    assert_predicate file, :persisted?
    assert_equal file_fixture("tone.wav").binread, file.audio.download
  end

  test "needs a uid that is a hash or a checksum, used once per account" do
    assert build("crc-0a1b2c3d-4f00").valid?
    assert_not build("rain.mp3").valid?
    assert_not build("../etc/passwd").valid?
    assert_not build(UID.upcase).valid?
    assert_not build("").valid?

    upload(UID)
    assert_not build(UID).valid?
    assert build(UID, user: users(:other)).valid?
  end

  test "needs its audio, and something in it" do
    assert_equal [ "Audio must be attached" ], @user.sound_files.new(uid: UID).tap(&:valid?).errors.full_messages

    empty = @user.sound_files.new(uid: UID)
    empty.audio.attach(io: StringIO.new(""), filename: "empty")
    assert_equal [ "Audio must not be empty" ], empty.tap(&:valid?).errors.full_messages
  end

  test "a saved session can only name files the account has" do
    upload(UID)

    assert @user.arrangements.new(name: "Dusk", score: SCORE, files: [ named(UID) ]).valid?

    missing = @user.arrangements.new(name: "Dusk", score: SCORE, files: [ named(UID), named(OTHER_UID) ])
    assert_not missing.valid?
    assert_equal [ "1 audio file was not uploaded" ], missing.errors.full_messages

    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, files: "none").valid?
    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, files: [ "a file" ]).valid?
    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, files: [ { "uid" => 3 } ]).valid?
  end

  test "another account's file does not count" do
    upload(UID, user: users(:other))

    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, files: [ named(UID) ]).valid?
  end

  test "a file goes once no saved session names it" do
    kept = upload(UID)
    dropped = upload(OTHER_UID)
    dusk = @user.arrangements.create!(name: "Dusk", score: SCORE, files: [ named(UID) ])
    dawn = @user.arrangements.create!(name: "Dawn", score: SCORE, files: [ named(UID), named(OTHER_UID) ])
    SoundFile.update_all(created_at: 2.hours.ago)

    # Saved again without it.
    dawn.update!(files: [ named(UID) ])
    assert_not SoundFile.exists?(dropped.id)
    assert SoundFile.exists?(kept.id)

    # Still named by the other session.
    dawn.destroy!
    assert SoundFile.exists?(kept.id)

    dusk.destroy!
    assert_not SoundFile.exists?(kept.id)
    assert_equal 0, ActiveStorage::Attachment.where(record_type: "SoundFile").count
  end

  test "a file just uploaded waits for the save that names it" do
    waiting = upload(UID)
    @user.arrangements.create!(name: "Dusk", score: SCORE).destroy!

    assert SoundFile.exists?(waiting.id)
  end

  test "pruning one account leaves another's files alone" do
    theirs = upload(UID, user: users(:other))
    SoundFile.update_all(created_at: 2.hours.ago)

    SoundFile.prune(@user)
    assert SoundFile.exists?(theirs.id)
  end

  test "goes with its account" do
    upload(UID)

    assert_difference -> { SoundFile.count }, -1 do
      @user.destroy!
    end
  end

  private
    def build(uid, user: @user)
      user.sound_files.new(uid: uid).tap do |file|
        file.audio.attach(io: file_fixture("tone.wav").open, filename: uid)
      end
    end

    def upload(uid, user: @user)
      build(uid, user: user).tap(&:save!)
    end

    # A file as the page lists it with a saved session; the server reads the uid.
    def named(uid)
      { "sampleId" => -1, "uid" => uid, "name" => "Rain.mp3", "file" => "audio/files/#{uid}.mp3", "type" => "audio/mpeg" }
    end
end

# A prune beside a save is two connections to the database, which a test that runs inside
# one transaction does not have. So this writes for real, and takes what it wrote away again.
class SoundFilePruneAtOnceTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup { @user = users(:owner) }

  teardown do
    Arrangement.delete_all
    SoundFile.destroy_all
    ActiveStorage::Blob.find_each(&:purge)
  end

  # The prune looks twice at what the saved sessions name: once to ask whether there is
  # anything to prune, and again inside the transaction that deletes.
  { 1 => "has asked whether there is anything to prune", 2 => "has looked inside its transaction" }.each do |look, at|
    test "a save that comes once a prune #{at} names no file that the prune then takes" do
      @user.sound_files.new(uid: SoundFileTest::UID).tap do |file|
        file.audio.attach(io: file_fixture("tone.wav").open, filename: SoundFileTest::UID)
      end.save!
      SoundFile.update_all(created_at: 2.hours.ago)
      naming_it = -> { Arrangement.new(user: @user, name: "Dusk", score: SoundFileTest::SCORE, files: [ { "uid" => SoundFileTest::UID } ]).save }

      after_its_look_at_what_is_named(naming_it, look: look) { SoundFile.prune(@user) }

      named = @user.arrangements.flat_map(&:file_uids)
      assert_equal named, @user.sound_files.where(uid: named).pluck(:uid)
    end
  end

  private
    # Runs the block, and has another connection save right after this one of the block's
    # looks at which files the saved sessions name. The save is given time to go in, and
    # where it has to wait for the block's own writes it is waited for after them.
    def after_its_look_at_what_is_named(save, look:)
      looked, saving = 0, nil
      looks = ActiveSupport::Notifications.subscribe("sql.active_record") do |event|
        next if saving || !event.payload[:sql].include?('"arrangements"."files"')
        next if (looked += 1) < look

        saving = Thread.new { ActiveRecord::Base.connection_pool.with_connection { save.call } }
        saving.join(0.3)
      end
      yield
      saving.value
    ensure
      ActiveSupport::Notifications.unsubscribe(looks)
    end
end
