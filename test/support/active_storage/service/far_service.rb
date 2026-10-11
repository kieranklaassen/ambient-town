require "active_storage/service/disk_service"
# The store's own library, for the errors a store that cannot be reached raises.
require "aws-sdk-s3"

module ActiveStorage
  # A store that is not the server's disk, for the tests: it keeps its files in a folder as
  # the disk service does, and like an object store it has no path to hand out, so whatever
  # is sent from it has to be read through it. It can be told to be out of reach, and counts
  # the pieces it is asked for.
  class Service::FarService < Service
    cattr_accessor :out_of_reach, default: false
    cattr_accessor :pieces_read, default: []

    def initialize(root:, **)
      @disk = Service::DiskService.new(root: root)
    end

    def upload(...) = reached { @disk.upload(...) }
    def download(...) = reached { @disk.download(...) }
    def delete(...) = reached { @disk.delete(...) }
    def delete_prefixed(...) = reached { @disk.delete_prefixed(...) }
    def exist?(...) = reached { @disk.exist?(...) }

    def download_chunk(key, range)
      reached do
        pieces_read << range
        @disk.download_chunk(key, range)
      end
    end

    private
      def reached
        raise Seahorse::Client::NetworkingError.new(SocketError.new("no route to the store")) if out_of_reach

        yield
      end
  end
end
