require "test_helper"

class PhotosTest < ActionDispatch::IntegrationTest
  setup do
    @restaurant = restaurants(:ippudo)
    @restaurant.update!(image: "https://example.com/link.jpg")
  end

  test "an uploaded photo replaces the link everywhere, until it is removed" do
    log_in
    assert_shown "https://example.com/link.jpg"

    patch restaurant_path(@restaurant), params: { restaurant: { photo_upload: upload } }
    assert_redirected_to @restaurant
    assert_shown "/rails/active_storage/"
    get css_select("img[alt='Ippudo']").first["src"]
    follow_redirect!
    assert_equal "image/webp", response.media_type

    # Saving other fields, or picking no file, keeps the photo
    patch restaurant_path(@restaurant), params: { restaurant: { cuisine: "Miso", photo_upload: "", remove_photo: "0" } }
    assert @restaurant.reload.photo.attached?

    patch restaurant_path(@restaurant), params: { restaurant: { remove_photo: "1" } }
    assert_shown "https://example.com/link.jpg"
  end

  test "a placeholder is shown everywhere when there is no photo" do
    log_in
    Restaurant.update_all(image: nil)
    [ root_path, rankings_path, my_visits_path, restaurant_path(@restaurant) ].each do |path|
      get path
      assert_select "img[src*='ramen-placeholder']", { minimum: 1 }, "no placeholder on #{path}"
    end
  end

  test "a photo carries the placeholder to use if it fails to load" do
    get restaurant_path(@restaurant)
    assert_select "img[alt='Ippudo'][data-controller=photo][data-photo-placeholder-value*='ramen-placeholder']"
  end

  test "a new photo wins when remove is ticked too" do
    log_in
    @restaurant.update!(photo_upload: photo_file)
    old_blob = @restaurant.photo.blob
    patch restaurant_path(@restaurant), params: { restaurant: { remove_photo: "1", photo_upload: upload } }
    assert @restaurant.reload.photo.attached?
    assert_not_equal old_blob, @restaurant.photo.blob
  end

  test "a photo can be added with a new restaurant" do
    log_in
    post restaurants_path, params: { restaurant: { name: "New", address: "3 St", photo_upload: upload } }
    assert Restaurant.find_by!(name: "New").photo.attached?
  end

  test "problems are shown in the form and the old photo stays" do
    log_in
    @restaurant.update!(photo_upload: photo_file)
    blob = @restaurant.photo.blob
    bad = Rack::Test::UploadedFile.new(StringIO.new("<svg/>"), "image/jpeg", original_filename: "a.jpg")
    patch restaurant_path(@restaurant), params: { restaurant: { photo_upload: bad } }
    assert_response :unprocessable_entity
    assert_select "[role=alert] li", "Photo must be a JPEG, PNG or WebP image"

    # A good photo next to another mistake must not break the form
    patch restaurant_path(@restaurant), params: { restaurant: { name: "", photo_upload: upload } }
    assert_response :unprocessable_entity
    assert_select "img[alt='Current photo']"
    assert_equal blob, @restaurant.reload.photo.blob
  end

  private

  def upload
    Rack::Test::UploadedFile.new(photo_file.path, "image/jpeg")
  end

  def assert_shown(source)
    [ root_path, rankings_path, my_visits_path, restaurant_path(@restaurant) ].each do |path|
      get path
      images = css_select("img[alt='Ippudo']")
      assert images.any?, "no photo on #{path}"
      images.each { |image| assert_includes image["src"], source, path }
    end
  end
end
