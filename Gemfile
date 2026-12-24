source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.4.13"

gem "rails", "~> 8.1.4", ">= 8.1.4.1"
gem "pg", "~> 1.5"
gem "puma", "~> 7.2", ">= 7.2.3"
gem "bootsnap", require: false
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"
gem "redis", "~> 5.0"
gem "bcrypt", "~> 3.1.7"
gem "omniauth-google-oauth2"
gem "omniauth-rails_csrf_protection"
gem "image_processing", "~> 2.0", ">= 2.0.3"
gem "ruby-vips", "~> 2.2", require: false # needs the libvips system library; image_processing loads it when used
gem "tailwindcss-rails"
gem "google-cloud-storage", "~> 1.11", require: false
gem "dotenv-rails", groups: [:development, :test]

# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"

group :development, :test do
  gem "debug", platforms: %i[ mri mingw x64_mingw ]

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
  gem "rack-mini-profiler"
  gem "listen", "~> 3.3"
end

group :production do
  gem "rails_12factor"
end
