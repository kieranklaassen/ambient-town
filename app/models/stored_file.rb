# A part of a file that is kept in the object store, as the body of an answer: read from the
# store a piece at a time as the answer goes out, so that a long recording is never held
# whole in the server's memory. The first piece is read when it is made, before the answer
# has begun: a file the store does not have, or a store that cannot be reached, is found out
# while the answer can still say so.
class StoredFile
  # What the server holds of the file at a time, for each download of one.
  PIECE = 4.megabytes

  def initialize(blob, part)
    @blob, @part = blob, part
    @first = read(@part.begin)
  end

  def each
    yield @first

    ((@part.begin + @first.bytesize)..@part.end).step(PIECE) { |from| yield read(from) }
  end

  private
    def read(from)
      @blob.service.download_chunk @blob.key, from..[ from + PIECE - 1, @part.end ].min
    end
end
