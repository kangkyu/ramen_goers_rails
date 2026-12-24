require "test_helper"

class PhotoUploadTest < ActiveSupport::TestCase
  test "stores a web-sized WebP without the photo's metadata" do
    file = photo_file(width: 3200, height: 2000) { |image| image.set_type!(GObject::GSTR_TYPE, "exif-ifd0-Artist", "Secret") }
    assert_includes Vips::Image.new_from_file(file.path).get_fields, "exif-data"

    restaurant = restaurants(:saimi)
    restaurant.update!(photo_upload: file)

    assert_equal "image/webp", restaurant.photo.content_type
    stored = Vips::Image.new_from_buffer(restaurant.photo.download, "")
    assert_equal [ 1600, 1000 ], [ stored.width, stored.height ]
    assert_empty stored.get_fields.grep(/exif/)
  end

  test "accepts PNG and WebP" do
    %w[png webp].each { |format| assert_nil PhotoUpload.new(photo_file(format: format)).error, format }
  end

  test "judges a file by its content, not its name" do
    [ "<svg onload='alert(1)'/>", "<html></html>", "" ].each do |content|
      assert_match "must be a JPEG", PhotoUpload.new(text_file(content)).error
    end
    assert_match "must be a JPEG", PhotoUpload.new("not a file").error
  end

  test "refuses damaged, oversized and enormous images" do
    assert_match "could not be read", PhotoUpload.new(text_file("\xFF\xD8\xFF\xE0 nonsense".b)).error

    big = photo_file
    File.truncate(big.path, PhotoUpload::MAX_BYTES + 1)
    assert_match "smaller than 10 MB", PhotoUpload.new(big).error

    assert_match "too many pixels", PhotoUpload.new(photo_file(width: 8000, height: 8000, format: "png")).error
  end

  private

  def text_file(content)
    Tempfile.new([ "photo", ".jpg" ], binmode: true).tap { |file| file.write(content); file.flush }
  end
end
