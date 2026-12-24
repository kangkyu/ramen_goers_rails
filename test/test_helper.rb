ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # A real image file; the block can edit its metadata
    def photo_file(width: 40, height: 30, format: "jpg", &block)
      require "vips"
      image = Vips::Image.black(width, height, bands: 3).copy(interpretation: :srgb)
      image = image.mutate(&block) if block
      file = Tempfile.new([ "photo", ".#{format}" ])
      image.write_to_file(file.path)
      file
    end
  end
end

class ActionDispatch::IntegrationTest
  def log_in(email: "ann@example.com", password: "secret1")
    post login_path, params: { email: email, password: password }
  end
end
