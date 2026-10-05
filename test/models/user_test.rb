require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "a new password signs every browser and device out, and no other change does" do
    user = users(:owner)
    user.sessions.create!

    assert_no_difference -> { user.sessions.count } do
      user.update!(email_address: "elsewhere@example.com")
    end
    assert_difference -> { user.sessions.count }, -1 do
      user.update!(password: "another password")
    end
  end

  test "the owner gets the fallback password outside production" do
    with_owner_password(nil) do
      assert User.owner.authenticate("ambient-live")
    end
  end

  test "the owner gets the password the environment names" do
    with_owner_password("a longer secret") do
      assert User.owner.authenticate("a longer secret")
      assert_not User.owner.authenticate("ambient-live")
    end
  end

  test "production refuses to create the owner without a password" do
    in_production do
      [ nil, "" ].each do |unset|
        with_owner_password(unset) do
          error = assert_raises(RuntimeError) { User.owner }
          assert_match "OWNER_PASSWORD is not set", error.message
        end
      end

      assert_not User.exists?(email_address: User::OWNER_EMAIL)
    end
  end

  test "production creates the owner with the password it is given" do
    in_production do
      with_owner_password("a longer secret") do
        assert User.owner.authenticate("a longer secret")
      end
    end
  end

  test "an owner that already exists needs no password, production included" do
    User.owner

    in_production do
      with_owner_password(nil) do
        assert_no_difference -> { User.count } do
          assert_equal User::OWNER_EMAIL, User.owner.email_address
        end
      end
    end
  end

  test "a name is refused in a sentence when it is too long, an address, more than a line, told a direction or blank" do
    {
      "a" * 41 => "A name is 1 to 40 characters.",
      "" => "A name is 1 to 40 characters.",
      "   " => "A name is 1 to 40 characters.",
      "robin@example.com" => "A name has no @ in it.",
      "Robin\nof the hill" => "A name is one line of plain text.",
      "Robin‮llih eht fo" => "A name is one line of plain text."
    }.each do |name, why|
      user = users(:other)

      assert_not user.update(name: name), "expected #{name.inspect} to be refused"
      assert_equal [ why ], user.errors[:name]
      assert_not_equal name, user.reload.name
    end
  end

  test "a name of 40 characters is kept, without the spaces around it and with one space where there were several" do
    user = users(:other)

    assert user.update(name: "  #{"a" * 19}   #{"b" * 20} ")
    assert_equal "#{"a" * 19} #{"b" * 20}", user.reload.name
  end

  test "an account from before there were names has none, and stays valid" do
    owner = User.owner

    assert_nil owner.name
    assert owner.update(password: "another password")
  end

  test "account is exactly the address, the name, the id and whether it makes invitations, which only the site's owner does" do
    other = users(:other)

    assert_equal({ email: "other@example.com", name: "Robin", id: other.public_id, invites: false }, other.account)
    assert_equal({ email: User::OWNER_EMAIL, name: nil, id: User.owner.public_id, invites: true }, User.owner.account)
  end

  test "the id an account is known by is the same each time, its own, and neither its address nor its row" do
    owner, other = users(:owner), users(:other)

    assert_equal owner.public_id, User.find(owner.id).public_id
    assert_not_equal owner.public_id, other.public_id
    assert_match(/\A[0-9a-f]{16}\z/, owner.public_id)
    assert_not_includes owner.public_id, owner.id.to_s
  end

  private
    def with_owner_password(password)
      previous = ENV["OWNER_PASSWORD"]
      password.nil? ? ENV.delete("OWNER_PASSWORD") : ENV["OWNER_PASSWORD"] = password
      yield
    ensure
      previous.nil? ? ENV.delete("OWNER_PASSWORD") : ENV["OWNER_PASSWORD"] = previous
    end

    def in_production
      previous = Rails.env
      Rails.env = "production"
      yield
    ensure
      Rails.env = previous
    end
end
