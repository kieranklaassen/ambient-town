# Samples and takes are uploaded through their own controllers, which need a
# sign-in. Rails also draws a direct upload route that anyone holding a CSRF
# token could use to put files on the volume, and the page hands a visitor a
# token. Nothing here uses it, so it answers as if it were not there.
Rails.application.config.to_prepare do
  ActiveStorage::DirectUploadsController.before_action { head :not_found }
end

# Nothing here reads what Rails finds out about an uploaded file (a sound's
# length, a picture's size), and finding it out is not free: a job copies the
# whole file off the volume to a temporary one and reads it through, which for
# a long recording is its size again in /tmp and tens of megabytes of the
# worker's memory, to learn nothing where the image has no ffprobe. With no
# analyzers a file is marked as looked at when it is attached, and no job runs.
Rails.application.config.active_storage.analyzers = []
