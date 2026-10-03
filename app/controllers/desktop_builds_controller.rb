# The desktop app's file. Anyone past early access downloads the published one. The owner's
# machine sends a new one (`npm run desktop:publish`): it announces the file with a small form
# and puts the bytes after it in slices, each at its byte offset.
class DesktopBuildsController < ApplicationController
  include AccountEndpoint

  OWNER_ONLY = "Only the owner's account can publish the app."
  NOT_THE_FILE = "The bytes that arrived are not the file that was announced, so the server has thrown them away. Publish it again."
  NO_LENGTH = "A slice is sent with its length, and is #{DesktopBuild::SLICE_LIMIT / 1.megabyte} MB at most."

  wrap_parameters false
  allow_unauthenticated_access if: :download_for_anyone?
  before_action :require_owner, only: %i[ create file ]
  before_action :set_build, only: :file
  rate_limit to: 30, within: 1.minute, only: :create, with: -> { render_error "Too many builds. Wait a moment and try again.", :too_many_requests }

  # The file. A link to a build that has since been replaced leads to the page that offers
  # the one there is now.
  def show
    build = DesktopBuild.published.find_by(id: params[:id])
    return redirect_to download_path unless build

    hand_to_the_server_in_front
    # Asked for the headers alone, nothing is sent whose length a server could count.
    response.headers["Content-Length"] = build.byte_size.to_s if request.head?
    send_file build.path, type: DesktopBuild::CONTENT_TYPE, filename: build.filename, disposition: "attachment"
  end

  # Announcing the same file twice makes one build: the answer says how much of it the server holds.
  def create
    build = DesktopBuild.announce(build_params)

    if build.persisted?
      render json: summary(build), status: build.previously_new_record? ? :created : :ok
    else
      render_error build.errors.full_messages.to_sentence, :unprocessable_entity
    end
  end

  # A slice of the file, as raw bytes. One the server already has is answered as if it had
  # just been written, since the sender sends a slice again when it did not hear the answer.
  def file
    offset, length = params[:offset].to_i, request.content_length.to_i
    return render_error NO_LENGTH, :unprocessable_entity unless length.between?(1, DesktopBuild::SLICE_LIMIT)

    if @build.receive(request.body, offset: offset, length: length)
      @build.destroyed? ? render_error(NOT_THE_FILE, :unprocessable_entity) : render(json: summary(@build))
    elsif @build.holds?(offset + length)
      render json: summary(@build)
    elsif offset + length > @build.byte_size
      render_error "That is more than the file that was announced.", :unprocessable_entity
    else
      render json: { error: "The server has #{@build.bytes_received} bytes of this file. Carry on from there.",
                     bytes_received: @build.bytes_received }, status: :conflict
    end
  end

  private
    # The file is for whoever the instrument is for: anyone, unless the login page stands in
    # front of everything. Sending one is the owner's.
    def download_for_anyone?
      action_name == "show" && !owner_only?
    end

    # In production Thruster stands in front of the app and marks every request as having
    # passed it; a client cannot, since Thruster writes its mark over whatever came. Told the
    # path, it sends the file itself and answers a request for a part of it, so a download
    # that was cut off carries on where it stopped. Rack would read the whole file out through
    # Ruby, and start over. Thruster also compresses what it does not know to be compressed, a
    # disk image included: that costs the shared machine its processor and the browser the
    # length it shows progress with. Saying the bytes go out as they are stops it.
    def hand_to_the_server_in_front
      return unless request.headers["X-Sendfile-Type"] == "X-Sendfile"

      request.set_header "sendfile.type", "X-Sendfile"
      response.headers["Content-Encoding"] = "identity"
      response.headers["Accept-Ranges"] = "bytes"
    end

    def require_owner
      render_error OWNER_ONLY, :forbidden unless Current.user.owner?
    end

    def set_build
      @build = DesktopBuild.find_by(id: params[:id]) or render_error("That build is not on the server. Publish it again.", :not_found)
    end

    def build_params
      params.permit(:filename, :byte_size, :sha256, :version, :commit, :arch, :notarized)
    end

    def summary(build)
      build.summary.merge(url: desktop_build_path(build))
    end

    # Someone who follows a link to the file before they have given the password is brought
    # to the page that offers it, not handed a download from the page that asked.
    def after_early_access_url
      download_url
    end
end
