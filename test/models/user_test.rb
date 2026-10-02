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
