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
        updates: build.updates_itself?, published_at: build.published_at.iso8601 }
    end

    # Someone sent a link to this page is brought back to it by the password.
    def after_early_access_url
      download_url
    end
end
