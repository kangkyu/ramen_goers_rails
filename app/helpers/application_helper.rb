module ApplicationHelper
  # Links people submit are validated when saved. Checking again here means a
  # "javascript:" URL is never rendered, however it got into the database.
  def external_link(label, url)
    return unless url.to_s.match?(%r{\Ahttps?://}i)

    link_to label, url, target: "_blank", rel: "noopener noreferrer", class: "text-primary hover:underline"
  end
end
