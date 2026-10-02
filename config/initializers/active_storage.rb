# Samples and takes are uploaded through their own controllers, which need a
# sign-in. Rails also draws a direct upload route that anyone holding a CSRF
# token could use to put files on the volume, and the page hands a visitor a
# token. Nothing here uses it, so it answers as if it were not there.
Rails.application.config.to_prepare do
  ActiveStorage::DirectUploadsController.before_action { head :not_found }
end
