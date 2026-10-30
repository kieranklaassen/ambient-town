require "test_helper"

class SoundFilesControllerTest < ActionDispatch::IntegrationTest
  UID = "9f86d081884c7d659a2feaa0c55ad015".freeze

  setup { @user = users(:owner) }

  test "everything needs a sign-in, and says so as JSON" do
    get sound_files_path
    assert_response :unauthorized
    assert_equal "Sign in to save sessions and open them again.", response.parsed_body["error"]

    post sound_files_path, params: { uid: UID, audio: audio }
    assert_response :unauthorized

    get sound_file_path(UID)
    assert_response :unauthorized
    assert_equal 0, SoundFile.count
  end

  test "create keeps the file and index lists what the account has" do
    sign_in_as(@user)

    assert_difference -> { @user.sound_files.count }, +1 do
      post sound_files_path, params: { uid: UID, audio: audio }
    end
    assert_response :created
    assert_equal({ "uid" => UID }, response.parsed_body)

    get sound_files_path
    assert_equal({ "sound_files" => [ UID ] }, response.parsed_body)
  end

  test "create keeps the file without a job that reads it through again" do
    sign_in_as(@user)

    assert_no_enqueued_jobs only: ActiveStorage::AnalyzeJob do
      post sound_files_path, params: { uid: UID, audio: audio }
    end
    assert_response :created
    assert_equal "audio/x-wav", @user.sound_files.sole.audio.content_type
  end

  test "create again with the same uid changes nothing" do
    sign_in_as(@user)
    post sound_files_path, params: { uid: UID, audio: audio }

    assert_no_difference -> { SoundFile.count } do
      post sound_files_path, params: { uid: UID, audio: audio }
    end
    assert_response :ok
    assert_equal({ "uid" => UID }, response.parsed_body)
  end

  test "the same file sent twice at once is in the account once, and neither upload is refused" do
    sign_in_as(@user)

    while_the_same_file_lands_from_elsewhere do
      post sound_files_path, params: { uid: UID, audio: audio }
    end

    assert_response :ok
    assert_equal({ "uid" => UID }, response.parsed_body)
    assert_equal 1, @user.sound_files.where(uid: UID).count
  end

  test "a file whose bytes the disk would not take is not in the account, and is taken when sent again" do
    sign_in_as(@user)

    while_the_disk_takes_nothing do
      assert_no_difference -> { SoundFile.count } do
        post sound_files_path, params: { uid: UID, audio: audio }
      end
      assert_response :insufficient_storage
      assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
    end

    get sound_files_path
    assert_equal [], response.parsed_body["sound_files"]

    post sound_files_path, params: { uid: UID, audio: audio }
    assert_response :created
    get sound_file_path(UID)
    assert_equal file_fixture("tone.wav").binread, response.body
  end

  test "create refuses what has no file, and a uid that is not one" do
    sign_in_as(@user)

    assert_no_difference -> { SoundFile.count } do
      post sound_files_path, params: { uid: UID }
      assert_response :unprocessable_entity
      assert_equal "Audio must be attached", response.parsed_body["error"]

      post sound_files_path, params: { uid: UID, audio: "not a file" }
      assert_response :unprocessable_entity

      post sound_files_path, params: { uid: "../etc", audio: audio }
      assert_response :unprocessable_entity
      assert_equal "Uid is not a sound file's id", response.parsed_body["error"]

      post sound_files_path, params: { audio: audio }
      assert_response :unprocessable_entity
    end
  end

  test "show hands the bytes back as they came, as something to save and not to play in place" do
    sign_in_as(@user)
    # Whatever it is said to be, and whatever it is: the page knows the kind from the session.
    post sound_files_path, params: { uid: UID, audio: fixture_file_upload("not_audio.txt", "text/html") }
    assert_response :created

    get sound_file_path(UID)
    assert_response :success
    assert_equal "application/octet-stream", response.media_type
    assert_match(/\Aattachment/, response.headers["Content-Disposition"])
    assert_equal file_fixture("not_audio.txt").binread, response.body
  end

  test "show hands the file over from the disk, never read whole into memory" do
    sign_in_as(@user)
    post sound_files_path, params: { uid: UID, audio: fixture_file_upload("not_audio.txt", "text/html") }

    get sound_file_path(UID)
    assert_equal ActiveStorage::Blob.service.path_for(@user.sound_files.find_by!(uid: UID).audio.key), controller.response.stream.to_path
  end

  test "behind the server that stands in front in production, that server is handed the file to send" do
    sign_in_as(@user)
    post sound_files_path, params: { uid: UID, audio: audio }

    get sound_file_path(UID), headers: { "X-Sendfile-Type" => "X-Sendfile" }

    assert_response :success
    assert_equal ActiveStorage::Blob.service.path_for(@user.sound_files.find_by!(uid: UID).audio.key), response.headers["X-Sendfile"]
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_empty response.body
  end

  test "with no server in front, nothing says the file is another's to send" do
    sign_in_as(@user)
    post sound_files_path, params: { uid: UID, audio: audio }

    get sound_file_path(UID)

    assert_nil response.headers["X-Sendfile"]
    assert_nil response.headers["Content-Encoding"]
    assert_predicate response.body, :present?
  end

  test "show cannot reach another account's file, or one that is not there" do
    sign_in_as(users(:other))
    post sound_files_path, params: { uid: UID, audio: audio }

    sign_in_as(@user)
    get sound_file_path(UID)
    assert_response :not_found
    assert_equal "That sound's file is not in your account.", response.parsed_body["error"]

    get sound_files_path
    assert_equal [], response.parsed_body["sound_files"]
  end

  test "a file that is gone from the disk is answered as one the account has not got, not with an error page" do
    sign_in_as(@user)
    post sound_files_path, params: { uid: UID, audio: audio }
    File.delete ActiveStorage::Blob.service.path_for(@user.sound_files.sole.audio.key)

    get sound_file_path(UID)
    assert_response :not_found
    assert_equal "That sound's file is not in your account.", response.parsed_body["error"]
  end

  test "a device's token reaches them as the cookie does" do
    post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
    headers = { "Authorization" => "Bearer #{response.parsed_body["token"]}" }

    post sound_files_path, params: { uid: UID, audio: audio }, headers: headers
    assert_response :created

    get sound_file_path(UID), headers: headers
    assert_response :success
    assert_equal file_fixture("tone.wav").binread, response.body
  end

  test "with an object store, a file is kept there and handed back from there as it was uploaded" do
    sign_in_as(@user)

    with_an_object_store do
      post sound_files_path, params: { uid: UID, audio: audio }
      assert_response :created
    end

    file = @user.sound_files.sole
    assert_equal "far", file.audio.blob.service_name
    assert_not File.exist?(ActiveStorage::Blob.service.path_for(file.audio.key))

    get sound_file_path(UID)
    assert_response :success
    assert_equal "application/octet-stream", response.media_type
    assert_equal file_fixture("tone.wav").binread, response.body
    assert_equal file_fixture("tone.wav").size.to_s, response.headers["Content-Length"]
  end

  test "a file the store would not take is not in the account, and is taken when sent again" do
    sign_in_as(@user)

    with_an_object_store do
      while_the_store_is_out_of_reach do
        assert_no_difference -> { SoundFile.count } do
          post sound_files_path, params: { uid: UID, audio: audio }
        end
        assert_response :insufficient_storage
        assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
      end

      post sound_files_path, params: { uid: UID, audio: audio }
      assert_response :created
      get sound_file_path(UID)
      assert_equal file_fixture("tone.wav").binread, response.body
    end
  end

  private
    def audio
      fixture_file_upload("tone.wav", "audio/wav")
    end

    # As with the disk full: the row is written, and the bytes that follow it are not.
    def while_the_disk_takes_nothing
      disk = ActiveStorage::Blob.service
      disk.define_singleton_method(:upload) { |*, **| raise Errno::ENOSPC }
      yield
    ensure
      disk.singleton_class.send(:remove_method, :upload)
    end

    # Another upload of the same file goes in right after the request's first look for it.
    def while_the_same_file_lands_from_elsewhere
      landed = false
      looks = ActiveSupport::Notifications.subscribe("sql.active_record") do |event|
        next if landed || !event.payload[:sql].include?('FROM "sound_files"')

        landed = true
        @user.sound_files.new(uid: UID).tap { |file| file.audio.attach(io: file_fixture("tone.wav").open, filename: UID) }.save!
      end
      yield
    ensure
      ActiveSupport::Notifications.unsubscribe(looks)
    end
end
