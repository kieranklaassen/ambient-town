# The page the desktop app is downloaded from. It is behind early access with the rest of the
# site, unless the app is handed to anyone meanwhile (MacAppForAnyone), and asks for no
# sign-in: the app is for whoever the instrument is for.
class DownloadsController < InertiaController
  include MacAppForAnyone

  allow_without_early_access if: :mac_app_for_anyone?
  allow_unauthenticated_access unless: :owner_only?
  before_action :resume_session

  def show
    render inertia: "download/show", props: { build: offer(DesktopBuild.latest), owner: Current.user&.owner? || false }
  end

  private
    # What the page says of the build, and where its file is.
    def offer(build)
      return unless build

      { url: desktop_build_path(build), filename: build.filename, byte_size: build.byte_size, version: build.version,
        commit: build.commit.to_s.first(7).presence, chips: build.chips, notarized: build.notarized,
        updates: updates(build), published_at: build.published_at.iso8601 }
    end

    # What the page may say of how a copy of the build is kept up to date, by who the feed
    # hands the update archive to (DesktopUpdatesController#may_download?): any copy where the
    # site is not in early access or the app is for anyone, a copy that is signed in where
    # the code stands in front, and none on a site that is its owner's alone. Nil is a build
    # the page says nothing of.
    def updates(build)
      return if owner_only? || !build.updates_itself?

      (mac_app_for_anyone? || !EarlyAccess.required?) ? "always" : "signed_in"
    end

    # Someone sent a link to this page is brought back to it by the password.
    def after_early_access_url
      download_url
    end
end
