require "test_helper"

# config/deploy.yml asks for Every's key, secret and client id only where the door is set up
# (EVERY_CLIENT_ID in .kamal/deploy.env), so a deploy without the door needs nothing new.
class EveryDoorDeployTest < ActiveSupport::TestCase
  A_DEPLOY = { "KAMAL_SERVICE" => "ambient", "KAMAL_IMAGE" => "someone/ambient", "KAMAL_HOSTS" => "203.0.113.1",
               "KAMAL_PROXY_HOSTS" => "ambient.example", "KAMAL_REGISTRY_USERNAME" => "someone", "OWNER_EMAIL" => "owner@example.com" }.freeze
  A_STORE = { "R2_BUCKET" => "a-bucket", "R2_ENDPOINT" => "https://store.example" }.freeze
  EVERYS = %w[ EVERY_API_KEY EVERY_CLIENT_ID EVERY_CLIENT_SECRET ].freeze

  test "without the door's client id the deploy asks for nothing of Every's, with an object store or without" do
    [ {}, A_STORE, { "EVERY_CLIENT_ID" => " " } ].each do |set|
      rendered = deploy_file(set)

      assert_no_match "EVERY", rendered, set.inspect
      assert_empty EVERYS & asked_for(rendered), set.inspect
    end
  end

  test "with it the server is given the key and the secret as secrets and the client id in the clear, with an object store or without" do
    [ {}, A_STORE ].each do |store|
      env = YAML.safe_load(deploy_file(store.merge("EVERY_CLIENT_ID" => "a-client"))).fetch("env")

      assert_equal %w[ EVERY_API_KEY EVERY_CLIENT_SECRET ], env.fetch("secret").last(2), store.inspect
      assert_equal "a-client", env.fetch("clear").fetch("EVERY_CLIENT_ID"), store.inspect
      assert_not_includes env.fetch("secret"), "EVERY_CLIENT_ID"
      assert_empty env.fetch("clear").keys & %w[ EVERY_API_KEY EVERY_CLIENT_SECRET ]
      assert_equal store.key?("R2_BUCKET"), env.fetch("clear").key?("R2_BUCKET")
      assert_equal true, env.fetch("clear").fetch("SOLID_QUEUE_IN_PUMA"), "what follows the door's block is still read"
    end
  end

  private
    # config/deploy.yml as Kamal renders it, with `set` in place of the door's and the
    # store's own variables, whatever the shell exports.
    def deploy_file(set)
      names = A_DEPLOY.keys + A_STORE.keys + EVERYS
      previous = ENV.to_h.slice(*names)
      names.each { |name| ENV.delete(name) }
      ENV.update(A_DEPLOY.merge(set))

      ERB.new(Rails.root.join("config/deploy.yml").read).result
    ensure
      names.each { |name| ENV.delete(name) }
      ENV.update(previous)
    end

    # Every name the rendered file asks the environment or the secrets for.
    def asked_for(rendered)
      env = YAML.safe_load(rendered).fetch("env")
      env.fetch("secret") + env.fetch("clear").keys
    end
end
