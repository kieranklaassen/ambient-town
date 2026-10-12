# What the desktop build tests share: builds kept out of the repo's storage, the bytes of a
# small stand-in for the disk image and of one for the update archive, and a build of either
# kind that the server already has.
module DesktopBuildTestHelper
  extend ActiveSupport::Concern

  # Bytes that are no valid text in any encoding, more than one read's worth of them.
  IMAGE = Random.new(21).bytes(50_000).freeze
  OTHER_IMAGE = Random.new(22).bytes(30_000).freeze
  # The same app as a zip, which a copy of the app fetches to update itself.
  ARCHIVE = Random.new(23).bytes(40_000).freeze
  OTHER_ARCHIVE = Random.new(24).bytes(20_000).freeze

  included do
    # Each test keeps its builds in a directory of its own: the workers run side by side.
    setup do
      @held_builds_root = DesktopBuild.root
      DesktopBuild.root = Pathname(Dir.mktmpdir("desktop_builds", Rails.root.join("tmp")))
    end

    teardown do
      FileUtils.rm_rf DesktopBuild.root
      DesktopBuild.root = @held_builds_root
    end
  end

  # What the machine that built the app announces of it.
  def announcement(bytes = IMAGE, **attributes)
    { filename: "Ambient-Town-mac-universal.dmg", byte_size: bytes.bytesize, sha256: Digest::SHA256.hexdigest(bytes),
      version: "0.1.0", commit: "1739dd4c0ffee1739dd4c0ffee1739dd4c0ffee0", arch: "universal", notarized: false, **attributes }
  end

  # A build that was announced and has none of its bytes yet.
  def announce_build(bytes = IMAGE, **attributes)
    DesktopBuild.announce(announcement(bytes, **attributes)).tap { |build| raise build.errors.full_messages.to_sentence unless build.persisted? }
  end

  # A build the page offers: announced, sent whole and found to be the file that was announced.
  def publish_build(bytes = IMAGE, **attributes)
    announce_build(bytes, **attributes).tap { |build| build.receive(StringIO.new(bytes), offset: 0, length: bytes.bytesize) }
  end

  # What the machine that built the app announces of its update archive.
  def update_announcement(bytes = ARCHIVE, **attributes)
    announcement(bytes, kind: "update", filename: "Ambient-Town-mac-universal.zip", **attributes)
  end

  # An update archive that was announced and has none of its bytes yet.
  def announce_update(bytes = ARCHIVE, **attributes)
    announce_build(bytes, **update_announcement(bytes, **attributes))
  end

  # An update archive a copy of the app is handed: announced, sent whole and found to be the file.
  def publish_update(bytes = ARCHIVE, **attributes)
    publish_build(bytes, **update_announcement(bytes, **attributes))
  end

  # The site's own STATION_COMPAT, as app/frontend/station/compat.ts would say it. Nil is a
  # site that cannot read its number.
  def with_station_compat(number)
    held, StationCompat.number = StationCompat.number, number
    yield
  ensure
    StationCompat.number = held
  end
end
