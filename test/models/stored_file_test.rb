require "test_helper"

class StoredFileTest < ActiveSupport::TestCase
  BYTES = Random.new(7).bytes(StoredFile::PIECE * 2 + 1000).freeze

  setup { @blob = ActiveStorage::Blob.create_and_upload!(io: StringIO.new(BYTES), filename: "long.wav", service_name: :far) }

  test "the whole file is read from the store a piece at a time, and comes out as it went in" do
    read = pieces_read_from_the_store do
      assert_equal BYTES, StoredFile.new(@blob, 0..BYTES.bytesize - 1).enum_for(:each).to_a.join
    end

    piece = StoredFile::PIECE
    assert_equal [ 0..piece - 1, piece..piece * 2 - 1, piece * 2..BYTES.bytesize - 1 ], read
  end

  test "a part of it is that part, to the byte" do
    piece = StoredFile::PIECE

    { 0..0 => 1, 10..19 => 1, piece - 1..piece => 1, 5..piece + 4 => 1, 5..piece + 5 => 2, BYTES.bytesize - 3..BYTES.bytesize - 1 => 1 }.each do |part, asks|
      read = pieces_read_from_the_store do
        assert_equal BYTES.byteslice(part), StoredFile.new(@blob, part).enum_for(:each).to_a.join, part.inspect
      end
      assert_equal asks, read.size, part.inspect
    end
  end

  test "the first piece is read when it is made, so a file the store lacks is found out before an answer begins" do
    @blob.service.delete @blob.key

    assert_raises(ActiveStorage::FileNotFoundError) { StoredFile.new(@blob, 0..9) }
    while_the_store_is_out_of_reach do
      assert_raises(Seahorse::Client::NetworkingError) { StoredFile.new(@blob, 0..9) }
    end
  end

  test "read twice, it is the same bytes twice" do
    file = StoredFile.new(@blob, 100..StoredFile::PIECE + 200)

    assert_equal file.enum_for(:each).to_a.join, file.enum_for(:each).to_a.join
  end
end
