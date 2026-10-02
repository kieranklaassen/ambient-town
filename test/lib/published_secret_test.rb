require "test_helper"

class PublishedSecretTest < ActiveSupport::TestCase
  test "a secret_key_base whose fingerprint is listed is refused, by name of the remedy" do
    stub_const(PublishedSecret, :FINGERPRINTS, [ Digest::SHA256.hexdigest("known to all") ]) do
      assert PublishedSecret.include?("known to all")

      error = assert_raises(RuntimeError) { PublishedSecret.refuse("known to all") }
      assert_match "DEPLOYING.md", error.message
      assert_no_match "known to all", error.message
    end
  end

  test "any other is let through, an unset one included" do
    stub_const(PublishedSecret, :FINGERPRINTS, [ Digest::SHA256.hexdigest("known to all") ]) do
      assert_not PublishedSecret.include?("known to one")
      assert_nil PublishedSecret.refuse("known to one")
      assert_nil PublishedSecret.refuse(nil)
    end
  end
end
