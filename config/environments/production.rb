require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true

  config.consider_all_requests_local = false
  config.action_controller.perform_caching = true

  config.cache_store = :memory_store, { size: 64.megabytes }

  # Without a bucket, photos go to the local disk, which must be a persistent volume.
  # Heroku has none: uploads there are lost on every restart, so set GCS_BUCKET.
  config.active_storage.service = ENV["GCS_BUCKET"].present? ? :google : :local

  config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present?

  config.assets.compile = false
  config.assets.digest = true

  config.log_level = :info

  config.log_to_stdout = true

  config.logger = ActiveSupport::TaggedLogging.new(Logger.new(STDOUT))
end
