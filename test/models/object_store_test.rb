require "test_helper"

class ObjectStoreTest < ActiveSupport::TestCase
  ALL = { "R2_ENDPOINT" => "https://0123abcd.r2.cloudflarestorage.com", "R2_BUCKET" => "ambient-town",
          "R2_ACCESS_KEY_ID" => "an id", "R2_SECRET_ACCESS_KEY" => "a secret" }.freeze
  # A key the store's library finds by itself where it is given none.
  AMBIENT = { "AWS_ACCESS_KEY_ID" => "another id", "AWS_SECRET_ACCESS_KEY" => "another secret" }.freeze

  test "with none of its settings there is no store, and nothing is wrong" do
    assert_nil ObjectStore.service({})
    assert_not ObjectStore.set_up?({})
    assert_nil ObjectStore.fault({})
    assert_equal "the server's disk", ObjectStore.summary({})
  end

  test "with all four the store is the service audio goes to, and its summary has nothing of the key in it" do
    assert_equal :r2, ObjectStore.service(ALL)
    assert_nil ObjectStore.fault(ALL)
    assert_equal "the bucket ambient-town at https://0123abcd.r2.cloudflarestorage.com", ObjectStore.summary(ALL)
    assert_no_match(/an id|a secret/, ObjectStore.summary(ALL))
  end

  test "a setting with only spaces or a line break around it is that setting" do
    padded = ALL.transform_values { |value| " #{value}\n" }

    assert_equal :r2, ObjectStore.service(padded)
    assert_equal ObjectStore.summary(ALL), ObjectStore.summary(padded)
  end

  test "half set up is the disk, and the fault names what is missing and never a value" do
    ALL.each_key do |left_out|
      some = ALL.except(left_out)

      assert_nil ObjectStore.service(some), left_out
      assert_match(/\A#{left_out} is not set, so audio is kept on the server's disk\./, ObjectStore.fault(some))
      assert_no_match(/an id|a secret/, ObjectStore.fault(some))
    end

    assert_match(/\AR2_BUCKET and R2_SECRET_ACCESS_KEY are not set/, ObjectStore.fault(ALL.except("R2_BUCKET", "R2_SECRET_ACCESS_KEY")))
    assert_nil ObjectStore.service(ALL.merge("R2_BUCKET" => "  "))
  end

  test "an endpoint that is no bare address is the disk, and the fault says what one looks like" do
    [ "0123abcd.r2.cloudflarestorage.com", "https://0123abcd.r2.cloudflarestorage.com/ambient-town",
      "https://0123abcd.r2.cloudflarestorage.com/", "ftp://example.com", "https://exa mple.com" ].each do |endpoint|
      wrong = ALL.merge("R2_ENDPOINT" => endpoint)

      assert_nil ObjectStore.service(wrong), endpoint
      assert_match(/\AR2_ENDPOINT is not an address like https:/, ObjectStore.fault(wrong))
    end

    assert_equal :r2, ObjectStore.service(ALL.merge("R2_ENDPOINT" => "http://127.0.0.1:9000"))
  end

  test "the store's entry in config/storage.yml builds an S3 service for R2 from the four settings" do
    with_the_environment(ALL) do
      service = ActiveStorage::Service.configure(:r2, services_in_the_file)
      settings = service.client.client.config

      assert_instance_of ActiveStorage::Service::S3Service, service
      assert_equal "ambient-town", service.bucket.name
      assert_equal "https://0123abcd.r2.cloudflarestorage.com", settings.endpoint.to_s
      assert_equal "auto", settings.region
      assert settings.force_path_style
      assert_equal "when_required", settings.request_checksum_calculation
      assert_equal "when_required", settings.response_checksum_validation
      assert_equal 4.gigabytes, service.multipart_upload_threshold
      assert_equal({}, service.upload_options)
      assert_not service.public?
    end
  end

  test "the store is asked with the key it was given, whatever key of the library's own the environment has" do
    with_the_environment(ALL.merge(AMBIENT)) do
      key = ActiveStorage::Service.configure(:r2, services_in_the_file).client.client.config.credentials

      assert_equal [ "an id", "a secret" ], [ key.access_key_id, key.secret_access_key ]
    end
  end

  test "with any of the four settings missing the store has no entry in config/storage.yml, and none is built" do
    without_the_key = ALL.except("R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY")
    with_no_address = ALL.merge("R2_ENDPOINT" => "0123abcd.r2.cloudflarestorage.com")

    [ {}, without_the_key, with_no_address, *ALL.keys.map { |left_out| ALL.except(left_out) } ].each do |some|
      # With a key of the library's own in the environment, which it would take up were it built.
      with_the_environment(some.merge(AMBIENT)) do
        services = services_in_the_file

        assert_not_includes services.keys, :r2, some.keys.to_sentence
        assert_raises(KeyError) { ActiveStorage::Service::Registry.new(services).fetch(:r2) }
      end
    end
  end

  test "a file that went to the store is out of reach with the address and the bucket set and the key missing" do
    in_the_store = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("there"), filename: "there.wav", service_name: :far)
    in_the_store.update_column :service_name, "r2"

    with_the_environment(ALL.merge(AMBIENT)) do
      with_the_services_of_the_file { assert ObjectStore.reaches?(ActiveStorage::Blob.find(in_the_store.id)) }
    end

    with_the_environment(ALL.except("R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY").merge(AMBIENT)) do
      with_the_services_of_the_file do
        assert_not ObjectStore.reaches?(ActiveStorage::Blob.find(in_the_store.id))
        assert_nil ObjectStore.service
      end
    end
  end

  test "the errors of a store that cannot be reached are named for a rescue once its library is loaded" do
    far_store # loads the library, as building the store's own service does

    assert_equal [ Aws::Errors::ServiceError, Seahorse::Client::NetworkingError ], ObjectStore.errors
  end

  test "a kept file is in a store when its service has no path on the disk to hand out" do
    on_disk = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("here"), filename: "here.wav")
    far = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("there"), filename: "there.wav", service_name: :far)

    assert_not ObjectStore.holds?(on_disk)
    assert ObjectStore.holds?(far)
  end

  test "a file that went to the store cannot be asked for once the store's settings are gone" do
    in_the_store = ActiveStorage::Blob.create_and_upload!(io: StringIO.new("there"), filename: "there.wav", service_name: :far)
    in_the_store.update_column :service_name, "r2"

    assert ObjectStore.reaches?(ActiveStorage::Blob.create_and_upload!(io: StringIO.new("here"), filename: "here.wav"))
    assert_not ObjectStore.reaches?(ActiveStorage::Blob.find(in_the_store.id))
  end

  private
    # The store's settings, and a key of the library's own, as the server's environment has them.
    def with_the_environment(values)
      names = ObjectStore::SETTINGS + AMBIENT.keys
      held = ENV.to_h.slice(*names)
      names.each { |name| values.key?(name) ? ENV[name] = values[name] : ENV.delete(name) }
      yield
    ensure
      names.each { |name| held.key?(name) ? ENV[name] = held[name] : ENV.delete(name) }
    end

    # What config/storage.yml says with the environment as it stands: read once as the server starts.
    def services_in_the_file
      ActiveSupport::ConfigurationFile.parse(Rails.root.join("config/storage.yml")).deep_symbolize_keys
    end

    def with_the_services_of_the_file
      started_with = ActiveStorage::Blob.services
      ActiveStorage::Blob.services = ActiveStorage::Service::Registry.new(services_in_the_file)
      yield
    ensure
      ActiveStorage::Blob.services = started_with
    end
end
