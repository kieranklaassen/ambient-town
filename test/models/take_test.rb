require "test_helper"

class TakeTest < ActiveSupport::TestCase
  SCORE = { "id" => "ambient-live", "tracks" => [] }.freeze
  UID = "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11".freeze
  OTHER_UID = "7c1d2a90-33aa-4b1e-8d6f-5a4e1b2c3d4e".freeze

  setup { @user = users(:owner) }

  test "keeps a WAV under the uid the browser gave it" do
    take = upload(UID)

    assert_predicate take, :persisted?
    assert_predicate take.audio, :attached?
    assert_equal file_fixture("tone.wav").binread, take.audio.download
  end

  test "needs a uid of the right shape, used once per account" do
    assert_not build("take-1").valid?
    assert_not build("").valid?
    assert_not build("../#{UID}").valid?

    # A take that came in as an audio file a session carried goes by the file's uid.
    assert build("9f86d081884c7d659a2feaa0c55ad015").valid?
    assert build("9f86d081884c7d659a2feaa0c55ad015-2").valid?
    assert build("crc-0a1b2c3d-4f00").valid?
    assert_not build("9f86d081884c7d659a2feaa0c55ad015-two").valid?

    upload(UID)
    assert_not build(UID).valid?
    assert build(UID, user: users(:other)).valid?
  end

  test "needs its audio, and a WAV at that" do
    assert_equal [ "Audio must be attached" ], @user.takes.new(uid: UID).tap(&:valid?).errors.full_messages

    text = @user.takes.new(uid: UID)
    text.audio.attach(io: file_fixture("not_audio.txt").open, filename: "take.wav", content_type: "text/plain")
    assert_equal [ "Audio must be a WAV file" ], text.tap(&:valid?).errors.full_messages

    empty = @user.takes.new(uid: UID)
    empty.audio.attach(io: StringIO.new(""), filename: "take.wav", content_type: "audio/wav")
    assert_equal [ "Audio must not be empty" ], empty.tap(&:valid?).errors.full_messages
  end

  test "a saved session can only name takes the account has" do
    upload(UID)

    assert @user.arrangements.new(name: "Dusk", score: SCORE, takes: [ take(UID) ]).valid?

    missing = @user.arrangements.new(name: "Dusk", score: SCORE, takes: [ take(UID), take(OTHER_UID) ])
    assert_not missing.valid?
    assert_equal [ "The audio of 1 recorded take was not uploaded" ], missing.errors.full_messages

    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, takes: "none").valid?
    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, takes: [ "a take" ]).valid?
    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, takes: [ { "uid" => 3 } ]).valid?
  end

  test "another account's take does not count" do
    upload(UID, user: users(:other))

    assert_not @user.arrangements.new(name: "Dusk", score: SCORE, takes: [ take(UID) ]).valid?
  end

  test "a take goes once no saved session names it" do
    kept = upload(UID)
    dropped = upload(OTHER_UID)
    dusk = @user.arrangements.create!(name: "Dusk", score: SCORE, takes: [ take(UID) ])
    dawn = @user.arrangements.create!(name: "Dawn", score: SCORE, takes: [ take(UID), take(OTHER_UID) ])
    Take.update_all(created_at: 2.hours.ago)

    # Saved again without it.
    dawn.update!(takes: [ take(UID) ])
    assert_not Take.exists?(dropped.id)
    assert Take.exists?(kept.id)

    # Still named by the other session.
    dawn.destroy!
    assert Take.exists?(kept.id)

    dusk.destroy!
    assert_not Take.exists?(kept.id)
    assert_equal 0, ActiveStorage::Attachment.where(record_type: "Take").count
  end

  test "a take just uploaded waits for the save that names it" do
    waiting = upload(UID)
    @user.arrangements.create!(name: "Dusk", score: SCORE).destroy!

    assert Take.exists?(waiting.id)
  end

  test "pruning one account leaves another's takes alone" do
    theirs = upload(UID, user: users(:other))
    Take.update_all(created_at: 2.hours.ago)

    Take.prune(@user)
    assert Take.exists?(theirs.id)
  end

  test "goes with its account" do
    upload(UID)

    assert_difference -> { Take.count }, -1 do
      @user.destroy!
    end
  end

  private
    def build(uid, user: @user)
      user.takes.new(uid: uid).tap do |take|
        take.audio.attach(io: file_fixture("tone.wav").open, filename: "#{uid}.wav", content_type: "audio/wav")
      end
    end

    def upload(uid, user: @user)
      build(uid, user: user).tap(&:save!)
    end

    # A take as the page lists it with a saved session; the server reads the uid.
    def take(uid)
      { "sampleId" => 3_000_000_001, "uid" => uid, "name" => "Take 1", "durationSec" => 1.0 }
    end
end

# A prune beside a save is two connections to the database, which a test that runs inside
# one transaction does not have. So this writes for real, and takes what it wrote away again.
class TakePruneAtOnceTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup { @user = users(:owner) }

  teardown do
    Arrangement.delete_all
    Take.destroy_all
    ActiveStorage::Blob.find_each(&:purge)
  end

  # The prune looks twice at what the saved sessions name: once to ask whether there is
  # anything to prune, and again inside the transaction that deletes.
  { 1 => "has asked whether there is anything to prune", 2 => "has looked inside its transaction" }.each do |look, at|
    test "a save that comes once a prune #{at} names no take that the prune then takes" do
      @user.takes.new(uid: TakeTest::UID).tap do |take|
        take.audio.attach(io: file_fixture("tone.wav").open, filename: "#{TakeTest::UID}.wav", content_type: "audio/wav")
      end.save!
      Take.update_all(created_at: 2.hours.ago)
      naming_it = -> { Arrangement.new(user: @user, name: "Dusk", score: TakeTest::SCORE, takes: [ { "uid" => TakeTest::UID } ]).save }

      after_its_look_at_what_is_named(naming_it, look: look) { Take.prune(@user) }

      named = @user.arrangements.flat_map(&:take_uids)
      assert_equal named, @user.takes.where(uid: named).pluck(:uid)
    end
  end

  private
    # Runs the block, and has another connection save right after this one of the block's
    # looks at which takes the saved sessions name. The save is given time to go in, and
    # where it has to wait for the block's own writes it is waited for after them.
    def after_its_look_at_what_is_named(save, look:)
      looked, saving = 0, nil
      looks = ActiveSupport::Notifications.subscribe("sql.active_record") do |event|
        next if saving || !event.payload[:sql].include?('"arrangements"."takes"')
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
