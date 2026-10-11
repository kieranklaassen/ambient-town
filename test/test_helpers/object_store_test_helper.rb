# Active Storage finds a service by its name under active_storage/service: the tests' store
# that is not the disk is under test/support.
$LOAD_PATH.unshift File.expand_path("../support", __dir__)

module ObjectStoreTestHelper
  # As with an object store set up: audio that is kept while this runs goes to the tests'
  # store (config/storage.yml, `far`), which has no path on the disk to hand out.
  def with_an_object_store
    asked = ObjectStore.method(:service)
    ObjectStore.define_singleton_method(:service) { |*| :far }
    yield
  ensure
    ObjectStore.define_singleton_method(:service, asked)
  end

  # As when the bucket cannot be reached: every call to the store raises what the store's
  # library raises then.
  def while_the_store_is_out_of_reach
    far_store.out_of_reach = true
    yield
  ensure
    far_store.out_of_reach = false
  end

  # The ranges the store was asked for while this ran.
  def pieces_read_from_the_store
    far_store.pieces_read.clear
    yield
    far_store.pieces_read.dup
  end

  def far_store
    ActiveStorage::Blob.services.fetch(:far).class
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include ObjectStoreTestHelper
end
