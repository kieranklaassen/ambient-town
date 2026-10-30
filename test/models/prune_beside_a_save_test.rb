require "test_helper"

# A save has its prunes after it is in (Arrangement's after_commit), and nearly every prune
# finds nothing. Another writer beside it is a second connection to the database, which a
# test that runs inside one transaction does not have. So this writes for real, and takes
# what it wrote away again.
class PruneBesideASaveTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  SCORE = { "id" => "ambient-live", "tracks" => [] }.freeze
  TAKE_UID = "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11".freeze
  FILE_UID = "9f86d081884c7d659a2feaa0c55ad015".freeze

  setup { @user = users(:owner) }

  teardown do
    Arrangement.delete_all
    [ Take, SoundFile ].each(&:destroy_all)
    ActiveStorage::Blob.find_each(&:purge)
  end

  test "a save that leaves nothing to prune does not wait for another writer once it is in" do
    dusk = @user.arrangements.create!(name: "Dusk", score: SCORE)

    with_another_writer_once_it_is_in { dusk.update!(name: "Dawn") }

    assert_equal "Dawn", dusk.reload.name
  end

  test "a delete that leaves nothing to prune does not wait for another writer once it is in" do
    dusk = @user.arrangements.create!(name: "Dusk", score: SCORE)

    with_another_writer_once_it_is_in { dusk.destroy! }

    assert_not Arrangement.exists?(dusk.id)
  end

  test "a prune that finds nothing opens no transaction" do
    @user.takes.new(uid: TAKE_UID).tap { |take| attach(take.audio) }.save!
    @user.sound_files.new(uid: FILE_UID).tap { |file| attach(file.audio) }.save!

    sent = sent_by { Take.prune(@user) } + sent_by { SoundFile.prune(@user) }

    assert_empty sent.grep(/\A(?:BEGIN|COMMIT)/i), "a prune that found nothing opened a transaction"
    assert @user.takes.exists?(uid: TAKE_UID) && @user.sound_files.exists?(uid: FILE_UID)
  end

  test "a prune that finds something to prune takes it in a transaction" do
    @user.takes.new(uid: TAKE_UID, created_at: 2.hours.ago).tap { |take| attach(take.audio) }.save!
    @user.sound_files.new(uid: FILE_UID, created_at: 2.hours.ago).tap { |file| attach(file.audio) }.save!

    [ -> { Take.prune(@user) }, -> { SoundFile.prune(@user) } ].each do |prune|
      sent = sent_by(&prune)
      began = sent.index { |sql| sql.start_with?("BEGIN") }
      looked = sent.rindex { |sql| sql.include?('FROM "arrangements"') }

      assert began && looked && began < looked, "what the saved sessions name was not read inside the transaction that deletes"
    end
    assert_not @user.takes.exists?(uid: TAKE_UID) || @user.sound_files.exists?(uid: FILE_UID)
  end

  private
    def attach(audio)
      audio.attach(io: file_fixture("tone.wav").open, filename: "tone.wav", content_type: "audio/wav")
    end

    # Runs the block, and has another connection take the database's write lock as soon as
    # the block's first write is in, and keep it until the block has ended. A block that
    # asks for the lock again waits for the whole of the database's timeout and is refused.
    def with_another_writer_once_it_is_in
      holding, release = Queue.new, Queue.new
      writer = nil
      commits = ActiveSupport::Notifications.subscribe("sql.active_record") do |event|
        next if writer || !event.payload[:sql].start_with?("COMMIT")

        writer = Thread.new do
          ActiveRecord::Base.connection_pool.with_connection do
            ActiveRecord::Base.transaction do
              @user.touch
              holding << true
              release.pop
            end
          end
        end
        holding.pop
      end

      yield
    ensure
      ActiveSupport::Notifications.unsubscribe(commits)
      release << true
      writer&.join
    end

    def sent_by
      sent = []
      all = ActiveSupport::Notifications.subscribe("sql.active_record") { |event| sent << event.payload[:sql] }
      yield
      sent
    ensure
      ActiveSupport::Notifications.unsubscribe(all)
    end
end
