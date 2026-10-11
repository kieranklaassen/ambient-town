namespace :object_store do
  desc "Say where accounts' audio is kept, and try the object store with a small file of its own"
  task check: :environment do
    abort "Object store: #{ObjectStore.fault}" if ObjectStore.fault

    held = ActiveStorage::Blob.group(:service_name).pluck(:service_name, Arel.sql("COUNT(*)"), Arel.sql("SUM(byte_size)"))
    held.each { |name, files, bytes| puts "Kept in #{name}: #{files} files, #{(bytes.to_i / 1.megabyte.to_f).round(1)} MB" }

    unless ObjectStore.set_up?
      puts "No object store is set up: audio is kept on the server's disk."
      puts "To use one, set #{ObjectStore::SETTINGS.to_sentence} in the server's environment (DEPLOYING.md)."
      next
    end

    # A file written, read back whole and in part, and removed: everything the server asks of
    # the store. It is the check's own file, under a name nothing else has, and no other is touched.
    service = ActiveStorage::Blob.services.fetch(ObjectStore::SERVICE)
    key, body = "object-store-check-#{SecureRandom.hex(8)}", SecureRandom.random_bytes(64.kilobytes)

    begin
      service.upload key, StringIO.new(body), checksum: Digest::MD5.base64digest(body)
      whole = service.download(key)
      part = service.download_chunk(key, 1000..1999)
      service.delete key
    rescue StandardError => error
      # The library's own words, which name the bucket and the fault and never the key.
      abort "The object store did not answer as it should: #{error.class}: #{error.message}"
    end

    abort "The object store handed back other bytes than it was given." unless whole == body && part == body.byteslice(1000, 1000)
    abort "The object store still has the check's file after it was asked to remove it." if service.exist?(key)

    puts "Audio that accounts keep goes to #{ObjectStore.summary}."
    puts "It took a file, handed it back whole and in part, and removed it."
  end
end
