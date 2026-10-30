require "test_helper"

# The picture a link's preview shows of the site, at /welcome.jpg: answered by the app, so
# that it is behind early access with the pages whose heads name it.
class WelcomePicturesControllerTest < ActionDispatch::IntegrationTest
  PICTURE = WelcomePicturesController::PICTURE

  test "where the site asks for no password anyone is sent the picture, as a picture, with no cookie" do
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

  test "it is no file of the build's: the server in front would send that to anyone before the app is asked" do
    assert_not Rails.public_path.join("welcome.jpg").exist?
  end

  # It is asked for as a picture, which has no use for the page that asks for the password:
  # it is refused in words, as a fetch is. Asked for as a page, it leads to that page.
  test "a stranger is not sent it while the site asks for the password, and it is no page to come back to" do
    with_early_access do
      [ {}, { "Accept" => "image/avif,image/webp,image/*,*/*;q=0.8" } ].each do |headers|
        get welcome_picture_path, headers: headers
        assert_response :forbidden, headers.inspect
        assert_equal({ "error" => EarlyAccessGate::LOCKED }, response.parsed_body, headers.inspect)
        assert_nil response.headers["Set-Cookie"], headers.inspect
      end

      get welcome_picture_path, headers: { "Accept" => "text/html" }
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: "let me in" }
      assert_redirected_to root_url
    end
  end

  test "a browser that has been let in is sent it, and so is one that is signed in" do
    with_early_access do
      let_in_by_early_access
      get welcome_picture_path
      assert_response :success
      assert_equal PICTURE.binread, response.body.b
      assert_nil response.headers["Set-Cookie"]
    end

    reset!

    with_early_access do
      sign_in_as(users(:other))
      get welcome_picture_path
      assert_response :success
    end
  end

  test "nothing tells a cache it may keep the picture for others" do
    with_early_access do
      let_in_by_early_access
      get welcome_picture_path

      assert_no_match(/public/, response.headers["Cache-Control"].to_s)
    end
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
