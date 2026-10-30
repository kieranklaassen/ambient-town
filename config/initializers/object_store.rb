# Says in the log, once the server is up, where an account's audio is kept from now on, and
# says it as an error when the object store is half set up: the server then keeps to its
# own disk, which is no reason for it not to start (app/models/object_store.rb).
Rails.application.config.after_initialize do
  ObjectStore.prepare

  if (fault = ObjectStore.fault)
    Rails.logger.error "Object store: #{fault}"
  else
    Rails.logger.info "Audio that accounts keep goes to #{ObjectStore.summary}."
  end
end
