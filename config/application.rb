require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module AmbientLive
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets pictures tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # The instrument opens for anyone, and signing in adds what the server keeps:
    # saved sessions, the uploaded library and the agent. Set AMBIENT_OWNER_ONLY=true
    # to put the login page in front of all of it instead.
    config.x.owner_only = ENV["AMBIENT_OWNER_ONLY"] == "true"

    # While the site is in early access, EARLY_ACCESS_PASSWORD is one password in
    # front of all of it, the landing page included: a browser without it is shown
    # the page that asks for it and nothing else. An account says more than the
    # password does, so the login page asks for none, unless AMBIENT_OWNER_ONLY is
    # set. Left unset, nothing is asked.
    config.x.early_access_password = ENV["EARLY_ACCESS_PASSWORD"].presence

    # The Mac app's download is in early access with the rest of the site. Set
    # MAC_APP_FOR_ANYONE=true to hand the app to anyone meanwhile: the download
    # page and the app's files then ask for no password. It opens nothing where
    # AMBIENT_OWNER_ONLY is set.
    config.x.mac_app_for_anyone = ENV["MAC_APP_FOR_ANYONE"] == "true"
  end
end
