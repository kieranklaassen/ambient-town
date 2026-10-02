require "test_helper"

class EarlyAccessTest < ActiveSupport::TestCase
  test "nothing is required until a password is set" do
    assert_not EarlyAccess.required?
    assert_not EarlyAccess.unlocked_by?("")
    assert_not EarlyAccess.unlocked_by?(nil)
    assert_not EarlyAccess.pass?(nil)

    with_password("let me in") { assert EarlyAccess.required? }
  end

  test "only the password unlocks" do
    with_password("let me in") do
      assert EarlyAccess.unlocked_by?("let me in")
      assert_not EarlyAccess.unlocked_by?("Let me in")
      assert_not EarlyAccess.unlocked_by?("")
      assert_not EarlyAccess.unlocked_by?(nil)
    end
  end

  test "the pass a browser keeps is not the password, and changes with it" do
    first = with_password("let me in") { EarlyAccess.pass }

    assert_not_includes first, "let me in"

    with_password("another one") do
      assert EarlyAccess.pass?(EarlyAccess.pass)
      assert_not EarlyAccess.pass?(first)
      assert_not EarlyAccess.pass?(nil)
    end
  end

  private
    def with_password(password)
      previous = Rails.configuration.x.early_access_password
      Rails.configuration.x.early_access_password = password
      yield
    ensure
      Rails.configuration.x.early_access_password = previous
    end
end
