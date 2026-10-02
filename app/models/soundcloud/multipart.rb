# A multipart/form-data body that Net::HTTP reads a piece at a time, so a large file goes from
# disk to the socket without being held in memory. Net::HTTP's own multipart form first copies the
# whole body to a temporary file, unless the request is chunked, which not every server takes.
class Soundcloud::Multipart
  # A field sent as a file. The io is anything that can be read and knows its size.
  Upload = Data.define(:io, :filename, :content_type)

  attr_reader :size

  # The fields are names with their text, or with an Upload. A block is told how many bytes
  # have been read so far, each time more of them are.
  def initialize(fields, &progress)
    @boundary = SecureRandom.hex(16)
    @pieces = fields.flat_map { |name, value| pieces_for(name, value) } << text("--#{@boundary}--\r\n")
    @size = @pieces.sum(&:size)
    @progress = progress
    @bytes_read = 0
  end

  def content_type
    "multipart/form-data; boundary=#{@boundary}"
  end

  # Net::HTTP calls this until it answers nil: up to that many more bytes, put in the buffer.
  def read(length, buffer = +"")
    return unless fill(buffer, length)

    @progress&.call(@bytes_read += buffer.bytesize)
    buffer
  end

  private
    def pieces_for(name, value)
      disposition = %(--#{@boundary}\r\nContent-Disposition: form-data; name="#{name}")

      if value.is_a?(Upload)
        [ text(%(#{disposition}; filename="#{value.filename}"\r\nContent-Type: #{value.content_type}\r\n\r\n)), value.io, text("\r\n") ]
      else
        [ text("#{disposition}\r\n\r\n#{value}\r\n") ]
      end
    end

    # As bytes, like the files: text and file pieces are read into the same buffer.
    def text(string)
      StringIO.new(string.b)
    end

    # From the piece being read, moving on to the next one when it runs out. Reading straight
    # into the caller's buffer keeps a large file from leaving a string behind for every read.
    def fill(buffer, length)
      while (piece = @pieces.first)
        return true if piece.read(length, buffer)

        @pieces.shift
      end
    end
end
