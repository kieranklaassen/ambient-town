require "test_helper"

class DirectUploadsTest < ActionDispatch::IntegrationTest
  BLOB = { filename: "tone.wav", byte_size: 44, checksum: "1B2M2Y8AsgTpgAmY7PhCfg==", content_type: "audio/wav" }.freeze

  test "nobody uploads straight to storage, signed in or not" do
    assert_no_difference -> { ActiveStorage::Blob.count } do
      post rails_direct_uploads_path, params: { blob: BLOB }, as: :json
      assert_response :not_found

      sign_in_as users(:owner)
      post rails_direct_uploads_path, params: { blob: BLOB }, as: :json
      assert_response :not_found
    end
  end
end
