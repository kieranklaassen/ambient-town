require "test_helper"

class SamplesControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:owner) }

  def wav_upload
    fixture_file_upload("tone.wav", "audio/wav")
  end

  test "create attaches an uploaded audio file to the signed-in user" do
    sign_in_as(@user)

    assert_difference -> { @user.samples.count } => 1 do
      post samples_path, params: { name: "Warm pad", audio_file: wav_upload }
    end

    assert_redirected_to root_path
    sample = @user.samples.last
    assert_equal "Warm pad", sample.name
    assert_predicate sample.audio_file, :attached?
  end

  test "create rejects a non-audio upload" do
    sign_in_as(@user)

    assert_no_difference -> { Sample.count } do
      post samples_path, params: { audio_file: fixture_file_upload("not_audio.txt", "text/plain") }
    end

    assert_redirected_to root_path
  end

  test "a sample whose audio the disk would not take is not in the library, and the form says so" do
    sign_in_as(@user)

    while_the_disk_takes_nothing do
      assert_no_difference -> { Sample.count } do
        post samples_path, params: { name: "Pad", audio_file: wav_upload }
      end
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_equal AccountEndpoint::NOT_STORED, inertia_props["props"]["errors"]["audio_file"]
    assert_equal [], inertia_props["props"]["samples"]
  end

  test "create signed out keeps the page and says to sign in" do
    assert_no_difference -> { Sample.count } do
      post samples_path, params: { audio_file: wav_upload }
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_equal "Sign in to upload to your library.", inertia_props["props"]["errors"]["audio_file"]
  end

  test "create goes to the login page when the app is the owner's alone" do
    with_owner_only do
      assert_no_difference -> { Sample.count } do
        post samples_path, params: { audio_file: wav_upload }
      end

      assert_redirected_to new_session_path
    end
  end

  test "destroy removes the user's own sample" do
    sign_in_as(@user)
    post samples_path, params: { name: "Doomed", audio_file: wav_upload }
    sample = @user.samples.last

    assert_difference -> { Sample.count } => -1 do
      delete sample_path(sample)
    end

    assert_redirected_to root_path
  end

  test "destroy cannot touch another user's sample" do
    sign_in_as(@user)
    post samples_path, params: { name: "Mine", audio_file: wav_upload }
    sample = @user.samples.last

    sign_in_as(users(:other))
    assert_no_difference -> { Sample.count } do
      delete sample_path(sample)
    end
    assert_response :not_found
  end

  test "destroy requires authentication" do
    sample = @user.samples.new(name: "Kept")
    sample.audio_file.attach(io: file_fixture("tone.wav").open, filename: "tone.wav", content_type: "audio/wav")
    sample.save!

    assert_no_difference -> { Sample.count } do
      delete sample_path(sample)
    end
    assert_redirected_to root_path
  end

  private
    # As with the disk full: the row is written, and the bytes that follow it are not.
    def while_the_disk_takes_nothing
      disk = ActiveStorage::Blob.service
      disk.define_singleton_method(:upload) { |*, **| raise Errno::ENOSPC }
      yield
    ensure
      disk.singleton_class.send(:remove_method, :upload)
    end
end
