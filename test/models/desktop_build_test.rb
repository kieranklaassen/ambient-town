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

  test "only a disk image is taken, under a name with no path in it" do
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
end
