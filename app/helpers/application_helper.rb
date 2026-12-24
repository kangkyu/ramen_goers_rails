module ApplicationHelper
  # An uploaded photo wins over a photo link
  def photo_source(restaurant)
    restaurant.photo.attached? ? url_for(restaurant.photo) : restaurant.image.presence
  end

  # Shows a placeholder when there is no photo, or when its link is broken
  def restaurant_photo(restaurant, **options)
    placeholder = image_path("ramen-placeholder.svg")
    source = photo_source(restaurant)
    return image_tag(placeholder, alt: "", **options) unless source

    image_tag source, alt: restaurant.name, loading: "lazy",
      data: { controller: "photo", action: "error->photo#replace", photo_placeholder_value: placeholder }, **options
  end

  # Links people submit are validated when saved. Checking again here means a
  # "javascript:" URL is never rendered, however it got into the database.
  def external_link(label, url)
    return unless url.to_s.match?(%r{\Ahttps?://}i)

    link_to label, url, target: "_blank", rel: "noopener noreferrer", class: "text-primary hover:underline"
  end
end
