require "test_helper"

# Two accounts and one piece, from the first share to its end: what each of the two is
# answered at every step, asked as the page asks, with the page's forgery token.
class SharedPieceTest < ActionDispatch::IntegrationTest
  SCORE = { "id" => "ambient-live", "tracks" => [ { "id" => "synth", "kind" => "instrument" } ], "groups" => [ { "id" => "clips" } ] }.freeze

  setup do
    @sam = users(:owner)
    @robin = users(:other)
    ActionController::Base.allow_forgery_protection = true
  end

  teardown { ActionController::Base.allow_forgery_protection = false }

  test "a piece is shared, opened and saved by both, saved over, and the share ends" do
    # Sam saves a piece and shares it with Robin's address.
    as @sam
    ask :post, arrangements_path, name: "Dusk", score: SCORE, made: []
    assert_response :created
    piece = response.parsed_body["id"]

    ask :post, arrangement_shares_path(piece), email_address: "Other@example.com"
    assert_response :created
    ask :get, arrangement_shares_path(piece)
    share = response.parsed_body["shares"].sole
    assert_equal [ "o…@example.com", false ], share.values_at("hint", "opened")
    assert_not share.key?("name")
    ask :get, arrangements_path
    assert_equal [ 1, 0, 0 ], response.parsed_body["arrangements"].sole.values_at("shared_with", "revision", "latest")
    assert_equal [], response.parsed_body["shared"]

    # Robin finds it under the pieces shared with them, not opened yet, and opens it.
    as @robin
    ask :get, arrangements_path
    assert_equal [], response.parsed_body["arrangements"]
    assert_equal @robin.public_id, response.parsed_body["account"]
    assert_equal [ { "id" => piece, "name" => "Dusk", "updated_at" => Arrangement.find(piece).updated_at.iso8601, "revision" => 0,
      "by" => "Sam", "saved_by" => { "name" => "Sam", "you" => false }, "opened" => false } ], response.parsed_body["shared"]
    ask :get, arrangement_path(piece)
    assert_response :success
    assert_equal [ "Dusk", SCORE, 0 ], response.parsed_body.values_at("name", "score", "revision")
    ask :get, arrangements_path
    assert_equal true, response.parsed_body["shared"].sole["opened"]

    # Sam's panel now shows Robin's name.
    as @sam
    ask :get, arrangement_shares_path(piece)
    assert_equal [ share["id"], "Robin", true ], response.parsed_body["shares"].sole.values_at("id", "name", "opened")

    # Robin saves the piece while Sam has it open with changes. Sam's save is refused and says who.
    robins = SCORE.merge("meta" => { "key" => { "root" => 2 } })
    as @robin
    ask :patch, arrangement_path(piece), name: "Robin's", score: robins, made: [], revision: 0
    assert_response :success
    assert_equal [ "Dusk", 1 ], response.parsed_body.values_at("name", "revision")

    sams = SCORE.merge("meta" => { "key" => { "root" => 7 } })
    as @sam
    ask :get, arrangements_path
    assert_equal [ 0, 1, { "name" => "Robin", "you" => false } ], response.parsed_body["arrangements"].sole.values_at("revision", "latest", "saved_by")
    ask :patch, arrangement_path(piece), name: "Dusk", score: sams, made: [], revision: 0
    assert_response :conflict
    assert_equal [ 1, { "name" => "Robin", "you" => false } ], response.parsed_body["current"].values_at("revision", "saved_by")
    assert_equal robins, Arrangement.find(piece).score

    # Keep mine: Sam saves over the revision the refusal named.
    ask :patch, arrangement_path(piece), name: "Dusk", score: sams, made: [], revision: 1
    assert_response :success
    assert_equal 2, response.parsed_body["revision"]
    ask :get, arrangements_path
    assert_equal [ 2, 2, { "name" => "Sam", "you" => true } ], response.parsed_body["arrangements"].sole.values_at("revision", "latest", "saved_by")

    # Sam ends the share while Robin has changes. Robin's save is refused as an ended share, and nothing is lost of Sam's.
    ask :delete, arrangement_share_path(piece, share["id"])
    assert_response :no_content

    as @robin
    ended = { "error" => "This piece is no longer shared with you.", "share" => "ended" }
    ask :patch, arrangement_path(piece), score: robins, made: [], revision: 2
    assert_response :forbidden
    assert_equal ended, response.parsed_body
    ask :get, arrangement_path(piece)
    assert_response :forbidden
    assert_equal ended, response.parsed_body
    ask :get, arrangements_path
    assert_equal [], response.parsed_body["shared"]
    assert_equal sams, Arrangement.find(piece).score

    # Robin keeps what their browser holds as a piece of their own.
    ask :post, arrangements_path, name: "Dusk", score: robins, made: []
    assert_response :created
    assert_equal [ @sam.id, @robin.id ], Arrangement.where(name: "Dusk").order(:id).pluck(:user_id)

    # Sam deletes the piece. Robin is still told the share ended, never that the piece is gone.
    as @sam
    ask :delete, arrangement_path(piece)
    assert_response :no_content
    ask :get, arrangement_path(piece)
    assert_response :not_found
    assert_equal({ "error" => "That saved session is gone.", "account" => @sam.public_id }, response.parsed_body)

    as @robin
    ask :get, arrangement_path(piece)
    assert_response :forbidden
    assert_equal ended, response.parsed_body
  end

  private
    # Signs the one browser of this test in as the person, and reads the page's forgery token as the page does.
    def as(person)
      sign_in_as person
      get root_path
      @token = Nokogiri::HTML(response.body).at_css("meta[name='csrf-token']")["content"]
    end

    def ask(method, path, body = nil)
      headers = { "Accept" => "application/json", "X-CSRF-Token" => @token }
      body ? send(method, path, params: body, headers: headers, as: :json) : send(method, path, headers: headers)
    end
end
