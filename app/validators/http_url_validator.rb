# Anyone signed in can submit links and we render them, so only allow http(s):
# this keeps out "javascript:" URLs.
class HttpUrlValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    uri = URI.parse(value)
    return if uri.is_a?(URI::HTTP) && uri.host.present?

    record.errors.add(attribute, "must be a link starting with http:// or https://")
  rescue URI::InvalidURIError
    record.errors.add(attribute, "is not a valid link")
  end
end
