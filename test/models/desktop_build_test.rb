require "test_helper"
require "test_helpers/desktop_build_test_helper"

class DesktopBuildTest < ActiveSupport::TestCase
  include DesktopBuildTestHelper

  test "a build is announced by its name, its size and the SHA-256 of its bytes" do
    build = DesktopBuild.announce(announcement)

    assert build.persisted?
    assert_equal "receiving", build.status
    assert_equal 0, build.bytes_received
    assert_equal "Apple and Intel chips", build.chips
    assert_nil DesktopBuild.latest
  end

  test "an announcement with something wrong in it is not kept, and says what" do
    { filename: "../../etc/passwd", sha256: "abc", byte_size: 0, arch: "ppc", commit: "not a commit", version: "" }.each do |field, value|
      build = DesktopBuild.announce(announcement(field => value))

      assert_not build.persisted?, "#{field} #{value.inspect} was kept"
      assert build.errors[field].any?
    end

    assert_not DesktopBuild.announce(announcement(byte_size: DesktopBuild::BYTE_LIMIT + 1)).persisted?
    assert_equal 0, DesktopBuild.count
  end

  test "a disk image is taken as a .dmg file, under a name with no path in it" do
    assert DesktopBuild.new(announcement).valid?
    assert DesktopBuild.new(announcement(filename: "Ambient-Town-mac-arm64.dmg")).valid?

    [ "Ambient Town.dmg", "app.zip", "a/b.dmg", ".dmg", "app.dmg.exe", "app.dmg\nmore" ].each do |name|
      assert_not DesktopBuild.new(announcement(filename: name)).valid?, "#{name.inspect} passed"
    end
  end

  test "a build without a commit is one made outside a checkout" do
    assert announce_build(commit: "").persisted?
  end

  test "the slices land at their offsets, and the last one publishes the file" do
    build = announce_build

    assert build.receive(StringIO.new(IMAGE[0, 20_000]), offset: 0, length: 20_000)
    assert_equal 20_000, build.bytes_received
    assert_not build.published?

    assert build.receive(StringIO.new(IMAGE[20_000..]), offset: 20_000, length: 30_000)
    assert build.published?
    assert_equal IMAGE, File.binread(build.path)
    assert_equal build, DesktopBuild.latest
  end

  test "a slice out of step is refused, and one sent twice counts once" do
    build = announce_build
    build.receive(StringIO.new(IMAGE[0, 20_000]), offset: 0, length: 20_000)

    assert_not build.receive(StringIO.new(IMAGE[30_000, 10_000]), offset: 30_000, length: 10_000)
    assert_not build.receive(StringIO.new(IMAGE[0, 20_000]), offset: 0, length: 20_000)
    assert build.holds?(20_000)
    assert_not build.holds?(40_000)
    assert_equal 20_000, build.reload.bytes_received
  end

  test "a slice past the end, an empty one and one over the limit are refused" do
    build = announce_build

    assert_not build.receive(StringIO.new(IMAGE + "more"), offset: 0, length: IMAGE.bytesize + 4)
    assert_not build.receive(StringIO.new(""), offset: 0, length: 0)
    assert_not build.receive(StringIO.new(IMAGE), offset: 0, length: DesktopBuild::SLICE_LIMIT + 1)
    assert_equal 0, build.reload.bytes_received
  end

  test "bytes that are not the announced file are thrown away, and the build before stays" do
    earlier = publish_build(OTHER_IMAGE)
    build = announce_build
    spoiled = IMAGE.dup.tap { |bytes| bytes.setbyte(100, bytes.getbyte(100) ^ 0xff) }

    assert build.receive(StringIO.new(spoiled), offset: 0, length: spoiled.bytesize)

    assert build.destroyed?
    assert_not File.exist?(build.path)
    assert_equal earlier, DesktopBuild.latest
    assert File.exist?(earlier.path)
  end

  test "a published build takes the place of the one before, file and all" do
    earlier = publish_build(OTHER_IMAGE)
    build = publish_build

    assert_equal [ build ], DesktopBuild.all.to_a
    assert_not File.exist?(earlier.path)
    assert_equal IMAGE, File.binread(build.path)
  end

  test "the build before is offered until the new one is whole" do
    earlier = publish_build(OTHER_IMAGE)
    build = announce_build
    build.receive(StringIO.new(IMAGE[0, 20_000]), offset: 0, length: 20_000)

    assert_equal earlier, DesktopBuild.latest
    assert_equal OTHER_IMAGE, File.binread(earlier.path)
  end

  test "announcing the same file again is the same build: a cut-off run carries on" do
    build = announce_build
    build.receive(StringIO.new(IMAGE[0, 20_000]), offset: 0, length: 20_000)

    again = DesktopBuild.announce(announcement)

    assert_equal build, again
    assert_equal 20_000, again.bytes_received
    assert_equal 1, DesktopBuild.count
  end

  test "announcing a published file again leaves it as it is" do
    build = publish_build

    assert_equal build, DesktopBuild.announce(announcement)
    assert DesktopBuild.announce(announcement).published?
    assert_not build.receive(StringIO.new(IMAGE), offset: 0, length: IMAGE.bytesize)
  end

  test "a build that was whole when the server stopped is checked when it is announced again" do
    build = announce_build
    File.binwrite build.path.tap { |path| FileUtils.mkdir_p path.dirname }, IMAGE
    build.update_columns(bytes_received: IMAGE.bytesize)

    assert_equal build, DesktopBuild.announce(announcement)
    assert_equal build, DesktopBuild.latest

    wrong = announce_build(OTHER_IMAGE)
    File.binwrite wrong.path, IMAGE.first(OTHER_IMAGE.bytesize)
    wrong.update_columns(bytes_received: OTHER_IMAGE.bytesize)

    again = DesktopBuild.announce(announcement(OTHER_IMAGE))
    assert_not_equal wrong.id, again.id
    assert_equal 0, again.bytes_received
    assert_not wrong.path.exist?
    assert_equal build, DesktopBuild.latest
  end

  test "a new announcement takes the place of one that was still arriving" do
    stale = announce_build(OTHER_IMAGE)
    stale.receive(StringIO.new(OTHER_IMAGE[0, 10_000]), offset: 0, length: 10_000)

    build = announce_build

    assert_equal [ build ], DesktopBuild.all.to_a
    assert_not File.exist?(stale.path)
  end

  test "an announcement with something wrong in it leaves the build that was arriving alone" do
    arriving = announce_build(OTHER_IMAGE)
    arriving.receive(StringIO.new(OTHER_IMAGE[0, 10_000]), offset: 0, length: 10_000)

    assert_not DesktopBuild.announce(announcement(arch: "ppc")).persisted?

    assert_equal [ arriving ], DesktopBuild.all.to_a
    assert_equal 10_000, arriving.reload.bytes_received
    assert File.exist?(arriving.path)
  end

  test "room is counted once the build that was arriving is out of the way" do
    arriving = announce_build(OTHER_IMAGE)
    held = DesktopBuild.headroom
    DesktopBuild.headroom = 1.exabyte

    build = DesktopBuild.announce(announcement)

    assert_equal [ DesktopBuild::NO_ROOM ], build.errors[:base]
    assert_not DesktopBuild.exists?(arriving.id)
  ensure
    DesktopBuild.headroom = held
  end

  test "a build the disk has no room for is refused before a byte is sent" do
    held = DesktopBuild.headroom
    DesktopBuild.headroom = 1.exabyte

    build = DesktopBuild.announce(announcement)

    assert_not build.persisted?
    assert_equal [ DesktopBuild::NO_ROOM ], build.errors[:base]
  ensure
    DesktopBuild.headroom = held
  end

  test "the free space of the disk the builds are on can be read here" do
    assert_operator DesktopBuild.free_bytes, :>, 0
  end

  test "deleting a build removes its file" do
    build = publish_build

    build.destroy

    assert_not File.exist?(build.path)
  end

  test "a build is a disk image unless it says it is an update archive" do
    assert_equal "image", announce_build.kind
    assert_equal "image", DesktopBuild.new(announcement(kind: nil)).kind
    assert_equal "image", DesktopBuild.new(announcement(kind: "")).kind
    assert_equal [ announce_build ], DesktopBuild.images.to_a

    archive = announce_update
    assert_equal "update", archive.kind
    assert_equal [ archive ], DesktopBuild.update_archives.to_a

    build = DesktopBuild.announce(announcement(OTHER_IMAGE, kind: "installer"))
    assert_not build.persisted?
    assert_equal [ "must be image or update" ], build.errors[:kind]
  end

  test "an update archive is taken as a .zip file, and each kind only under its own ending" do
    assert DesktopBuild.new(update_announcement).valid?
    assert DesktopBuild.new(update_announcement(filename: "Ambient-Town-mac-arm64.zip")).valid?

    [ "Ambient-Town-mac-universal.dmg", "Ambient Town.zip", "a/b.zip", ".zip", "app.zip.exe", "app.zip\nmore" ].each do |name|
      build = DesktopBuild.new(update_announcement(filename: name))

      assert_not build.valid?, "#{name.inspect} passed"
      assert_equal [ "must be the name of a .zip file" ], build.errors[:filename]
    end

    image = DesktopBuild.new(announcement(filename: "Ambient-Town-mac-universal.zip"))
    assert_not image.valid?
    assert_equal [ "must be the name of a .dmg file" ], image.errors[:filename]
  end

  test "each kind is kept under the ending of its kind, and sent as what it is" do
    image, archive = publish_build, publish_update

    assert_equal DesktopBuild.root.join("#{image.id}.dmg"), image.path
    assert_equal "application/x-apple-diskimage", image.content_type
    assert_equal DesktopBuild.root.join("#{archive.id}.zip"), archive.path
    assert_equal "application/zip", archive.content_type
    assert_equal ARCHIVE, File.binread(archive.path)
  end

  test "what the download page offers is the disk image, whatever was published last" do
    assert_nil DesktopBuild.latest_update

    image = publish_build
    archive = publish_update

    assert_equal image, DesktopBuild.latest
    assert_equal archive, DesktopBuild.latest_update
  end

  test "an update archive alone is nothing for the download page to offer" do
    archive = publish_update

    assert_nil DesktopBuild.latest
    assert_equal archive, DesktopBuild.latest_update
  end

  test "a disk image updates itself when Apple has checked it and an update archive is published" do
    image = publish_build(notarized: true)
    assert_not image.updates_itself?

    announce_update
    assert_not image.updates_itself?, "an archive that is still arriving is nothing to update from"

    publish_update
    assert image.updates_itself?
  end

  test "a disk image Apple has not checked does not update itself, whatever archive there is" do
    image = publish_build
    publish_update

    assert_not image.updates_itself?
  end

  test "a new disk image takes the place of the disk image, and leaves the update archive where it is" do
    earlier = publish_build(OTHER_IMAGE)
    archive = publish_update

    image = publish_build

    assert_equal [ archive, image ], DesktopBuild.order(:id).to_a
    assert_not File.exist?(earlier.path)
    assert_equal ARCHIVE, File.binread(archive.path)
    assert_equal archive, DesktopBuild.latest_update
  end

  test "a new update archive takes the place of the update archive, and leaves the disk image where it is" do
    image = publish_build
    earlier = publish_update(OTHER_ARCHIVE)

    archive = publish_update

    assert_equal [ image, archive ], DesktopBuild.order(:id).to_a
    assert_not File.exist?(earlier.path)
    assert_equal IMAGE, File.binread(image.path)
    assert_equal image, DesktopBuild.latest
    assert_equal archive, DesktopBuild.latest_update
  end

  test "a file that is arriving is given up only for a newer one of its own kind" do
    image = announce_build(OTHER_IMAGE)
    image.receive(StringIO.new(OTHER_IMAGE[0, 10_000]), offset: 0, length: 10_000)

    archive = announce_update(OTHER_ARCHIVE)
    archive.receive(StringIO.new(OTHER_ARCHIVE[0, 10_000]), offset: 0, length: 10_000)

    assert_equal 10_000, image.reload.bytes_received
    assert File.exist?(image.path)

    newer_archive = announce_update
    assert_equal [ image, newer_archive ], DesktopBuild.order(:id).to_a
    assert_not File.exist?(archive.path)

    newer_image = announce_build
    assert_equal [ newer_archive, newer_image ], DesktopBuild.order(:id).to_a
    assert_not File.exist?(image.path)
  end

  test "an update archive published while a disk image is arriving leaves it arriving, and the other way round" do
    image = announce_build
    image.receive(StringIO.new(IMAGE[0, 20_000]), offset: 0, length: 20_000)

    archive = publish_update

    assert archive.published?
    assert_equal 20_000, image.reload.bytes_received
    assert image.receive(StringIO.new(IMAGE[20_000..]), offset: 20_000, length: 30_000)
    assert image.published?

    arriving = announce_update(OTHER_ARCHIVE)
    publish_build(OTHER_IMAGE)

    assert DesktopBuild.exists?(arriving.id)
    assert_equal archive, DesktopBuild.latest_update
  end

  test "an update archive whose bytes are not the announced file is thrown away, and the disk image stays" do
    image = publish_build
    earlier = publish_update(OTHER_ARCHIVE)
    archive = announce_update

    assert archive.receive(StringIO.new(ARCHIVE.reverse), offset: 0, length: ARCHIVE.bytesize)

    assert archive.destroyed?
    assert_not File.exist?(archive.path)
    assert_equal [ image, earlier ], DesktopBuild.order(:id).to_a
  end

  test "a build says when it was made, the number its station pairs on and how it is signed" do
    build = announce_build(built_at: "2026-10-12T19:30:00.000Z", compat: 4, signed: "developer-id")

    assert_equal Time.utc(2026, 10, 12, 19, 30), build.built_at
    assert_equal 4, build.compat
    assert_equal "developer-id", build.signed
    assert_equal({ kind: "image", built_at: "2026-10-12T19:30:00.000Z", compat: 4 }, build.summary.slice(:kind, :built_at, :compat))
    assert_equal({ kind: "update", built_at: nil, compat: nil }, announce_update.summary.slice(:kind, :built_at, :compat))
  end

  test "a build that says none of that is taken, as every build from before it was said" do
    build = announce_build

    assert_nil build.built_at
    assert_nil build.compat
    assert_nil build.signed
  end

  test "what a build says of itself is refused when it cannot be read" do
    { built_at: "last Tuesday", compat: "four", signed: "by hand" }.each do |field, value|
      build = DesktopBuild.announce(announcement(field => value))

      assert_not build.persisted?, "#{field} #{value.inspect} was kept"
      assert build.errors[field].any?
    end

    assert_not DesktopBuild.new(announcement(compat: 0)).valid?
    assert_not DesktopBuild.new(announcement(compat: 4.5)).valid?
    [ "2026-10-12", "2026-10-12 19:30:00", 1_760_000_000 ].each { |said| assert_not DesktopBuild.new(announcement(built_at: said)).valid?, said.inspect }
    [ "2026-10-12T19:30:00Z", "2026-10-12T21:30:00.250+02:00", Time.utc(2026, 10, 12), nil, "" ].each do |said|
      assert DesktopBuild.new(announcement(built_at: said)).valid?, said.inspect
    end
    %w[ developer-id ad-hoc none ].each { |signed| assert DesktopBuild.new(announcement(signed: signed)).valid?, signed }
  end

  test "a build is newer than a copy of the app that was made before it" do
    build = publish_build(built_at: "2026-10-12T19:30:00.000Z")

    assert build.newer_than?(Time.utc(2026, 10, 12, 19, 29, 59), arch: "arm64")
    assert_not build.newer_than?(Time.utc(2026, 10, 12, 19, 30), arch: "arm64")
    assert_not build.newer_than?(Time.utc(2026, 10, 13), arch: "arm64")
  end

  test "a build from before a build said when it was made is placed by when it was published" do
    build = travel_to(Time.utc(2026, 10, 3, 2)) { publish_build }

    assert_nil build.built_at
    assert_equal Time.utc(2026, 10, 3, 2), build.made_at
    assert build.newer_than?(Time.utc(2026, 10, 3, 1), arch: "x64")
    assert_not build.newer_than?(Time.utc(2026, 10, 3, 3), arch: "x64")
  end

  test "a build is newer only for a copy on chips it runs on" do
    before = Time.utc(2026, 1, 1)
    universal = publish_build(built_at: "2026-10-12T19:30:00.000Z")
    apple = publish_update(arch: "arm64", built_at: "2026-10-12T19:30:00.000Z")

    assert universal.newer_than?(before, arch: "arm64")
    assert universal.newer_than?(before, arch: "x64")
    assert universal.newer_than?(before, arch: nil)

    assert apple.newer_than?(before, arch: "arm64")
    assert_not apple.newer_than?(before, arch: "x64")
    assert_not apple.newer_than?(before, arch: "universal")
    assert_not apple.newer_than?(before, arch: nil)
  end

  test "a build made for a later site than this one is held back until the site is that one" do
    before = Time.utc(2026, 1, 1)
    build = publish_build(built_at: "2026-10-12T19:30:00.000Z", compat: 5)

    with_station_compat(4) do
      assert build.held_back?
      assert build.newer_than?(before, arch: "arm64")
      assert_not build.offered_to?(before, arch: "arm64")
    end

    [ 5, 6 ].each do |site|
      with_station_compat(site) do
        assert_not build.held_back?
        assert build.offered_to?(before, arch: "arm64")
      end
    end
  end

  test "a copy is told of a build only when it is the newer one for it" do
    build = publish_update(arch: "arm64", built_at: "2026-10-12T19:30:00.000Z", compat: 4)

    with_station_compat(4) do
      assert build.offered_to?(Time.utc(2026, 10, 1), arch: "arm64")
      assert_not build.offered_to?(Time.utc(2026, 10, 1), arch: "x64")
      assert_not build.offered_to?(Time.utc(2026, 10, 13), arch: "arm64")
    end
  end

  test "nothing is held back where the site cannot read its number, or the build says none" do
    with_station_compat(nil) { assert_not publish_build(compat: 99).held_back? }
    with_station_compat(4) { assert_not publish_update.held_back? }
  end

  test "a pass names one update archive, and finds it again" do
    archive = publish_update

    assert_equal archive, DesktopBuild.for_pass(archive.pass)
    assert archive.passed_by?(archive.pass)
  end

  test "a pass is good for an hour" do
    archive = publish_update
    pass = archive.pass

    travel 59.minutes
    assert archive.passed_by?(pass)

    travel 2.minutes
    assert_not archive.passed_by?(pass)
    assert_nil DesktopBuild.for_pass(pass)
  end

  test "a pass is for that very archive: not for another build, and not once it was replaced" do
    image = publish_build
    earlier = publish_update(OTHER_ARCHIVE)
    pass = earlier.pass

    assert_not image.passed_by?(pass)

    archive = publish_update
    assert_nil DesktopBuild.for_pass(pass)
    assert_not archive.passed_by?(pass)
  end

  test "nothing else passes for a pass: no other signed name of a build, none of a disk image, none still arriving" do
    image, archive = publish_build, publish_update

    assert_nil DesktopBuild.for_pass(archive.signed_id)
    assert_nil DesktopBuild.for_pass(archive.signed_id(purpose: :device))
    assert_nil DesktopBuild.for_pass(image.pass)
    assert_nil DesktopBuild.for_pass(announce_update(OTHER_ARCHIVE).pass)

    [ nil, "", "not a pass", archive.id.to_s, [ archive.pass ], { pass: archive.pass } ].each do |given|
      assert_nil DesktopBuild.for_pass(given), given.inspect
    end
  end

  test "a copy of the app is told the facts of a newer build, and what to call it" do
    build = travel_to(Time.utc(2026, 10, 12, 19, 41, 7)) do
      publish_update(built_at: "2026-10-12T19:30:00.000Z", compat: 4, notarized: true)
    end

    assert_equal({ version: "0.1.0", commit: "1739dd4c0ffee1739dd4c0ffee1739dd4c0ffee0", built_at: "2026-10-12T19:30:00.000Z",
      published_at: "2026-10-12T19:41:07Z", notarized: true, compat: 4 }, build.facts)
    assert_equal "Ambient Town 0.1.0 (1739dd4)", build.title
  end

  test "a build made outside a checkout has no commit to tell, in its facts or its name" do
    build = publish_build(commit: "")

    assert_nil build.facts[:commit]
    assert_nil build.facts[:built_at]
    assert_equal "Ambient Town 0.1.0", build.title
  end
end
