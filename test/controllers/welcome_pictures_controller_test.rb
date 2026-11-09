require "test_helper"

# The picture a link's preview shows of the site, at /welcome.jpg, answered by the app.
class WelcomePicturesControllerTest < ActionDispatch::IntegrationTest
  PICTURE = WelcomePicturesController::PICTURE

  test "anyone is sent the picture, as a picture, with no cookie" do
    get welcome_picture_path

    assert_response :success
    assert_equal "/welcome.jpg", welcome_picture_path
    assert_equal "image/jpeg", response.media_type
    assert_equal PICTURE.binread, response.body.b
    assert_match(/\Ainline/, response.headers["Content-Disposition"])
    assert_nil response.headers["Set-Cookie"]
  end

  test "it is a JPEG of the size the heads that name it say" do
    bytes = PICTURE.binread

    assert_equal "\xFF\xD8\xFF".b, bytes.first(3)
    # The frame's header: its height and then its width, each in two bytes.
    frame = bytes.index(/\xFF[\xC0\xC2]/n)
    assert_equal [ 630, 1200 ], bytes[frame + 5, 4].unpack("nn")
  end

  test "anyone is sent it, signed in or not" do
    get welcome_picture_path
    assert_response :success
    assert_equal PICTURE.binread, response.body.b
    assert_nil response.headers["Set-Cookie"]

    reset!

    sign_in_as(users(:other))
    get welcome_picture_path
    assert_response :success
  end

  test "nothing tells a cache it may keep the picture for others" do
    get welcome_picture_path

    assert_no_match(/public/, response.headers["Cache-Control"].to_s)
  end

  test "what reads a link to preview it calls itself a browser too old for the instrument, and is sent the picture" do
    TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
      get welcome_picture_path, headers: { "User-Agent" => user_agent }
      assert_response :success, name
    end
  end

  test "behind the server that stands in front in production, that server sends the file" do
    get welcome_picture_path, headers: { "X-Sendfile-Type" => "X-Sendfile" }

    assert_response :success
    assert_equal PICTURE.to_s, response.headers["X-Sendfile"]
    assert_equal "identity", response.headers["Content-Encoding"]
  end

  test "an owner-only site keeps the sign-in in front of it" do
    with_owner_only do
      get welcome_picture_path
      assert_redirected_to new_session_path
    end
  end

  test "it has the one address" do
    [ "/welcome.jpeg", "/welcome.png", "/welcome.jpg.json", "/welcome/welcome.jpg" ].each do |path|
      get path
      assert_not_equal "image/jpeg", response.media_type, path
    end
  end
end
