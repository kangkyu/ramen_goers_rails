# Checks an uploaded photo and re-encodes it as a web-sized WebP. Any signed-in
# user can upload, so we never store the original: re-encoding drops anything
# that isn't image data, including the GPS location phones embed.
class PhotoUpload
  CONTENT_TYPES = %w[image/jpeg image/png image/webp].freeze
  MAX_BYTES = 10.megabytes
  MAX_PIXELS = 50_000_000 # a small file can unpack to a huge image
  MAX_SIDE = 1600

  attr_reader :error

  def initialize(file)
    @path = file.path if file.respond_to?(:path)
    @error = find_error
    @webp = convert unless @error
  end

  def attachable
    { io: @webp, filename: "photo.webp", content_type: "image/webp" }
  end

  private

  def find_error
    # Read the type from the file itself; its name and header can say anything
    if @path.nil? || CONTENT_TYPES.exclude?(File.open(@path, "rb") { |io| Marcel::MimeType.for(io) })
      "must be a JPEG, PNG or WebP image"
    elsif File.size(@path) > MAX_BYTES
      "must be smaller than 10 MB"
    end
  end

  def convert
    # Loaded here so the app can boot on machines without libvips
    require "image_processing/vips"

    image = Vips::Image.new_from_file(@path)
    if image.width * image.height > MAX_PIXELS
      @error = "has too many pixels"
      return
    end

    ImageProcessing::Vips.source(@path)
      .resize_to_limit(MAX_SIDE, MAX_SIDE)
      .convert("webp")
      .saver(strip: true, quality: 82)
      .call
  rescue Vips::Error
    @error = "could not be read. Is the file damaged?"
    nil
  end
end
