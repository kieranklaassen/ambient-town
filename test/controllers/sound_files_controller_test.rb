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

  test "a device's token reaches them as the cookie does" do
    post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
    headers = { "Authorization" => "Bearer #{response.parsed_body["token"]}" }

    post sound_files_path, params: { uid: UID, audio: audio }, headers: headers
    assert_response :created

    get sound_file_path(UID), headers: headers
    assert_response :success
    assert_equal file_fixture("tone.wav").binread, response.body
  end

  private
    def audio
      fixture_file_upload("tone.wav", "audio/wav")
    end
end
