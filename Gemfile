source "https://rubygems.org"
ruby "3.4.13"

gem "rails", "~> 8.1.4"
gem "sprockets-rails"
# Compiled from source: the precompiled build needs a newer glibc than the production server has.
gem "pg", "~> 1.6", force_ruby_platform: true
gem 'rack', '~> 3.2'
gem 'zeitwerk', '~> 2.7'
gem "puma", "~> 7.2"
gem "importmap-rails"
gem "rubyzip", "~> 3.10"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"

gem 'bootstrap', '~> 5.3.5'
gem 'dartsass-sprockets'
gem 'jquery-rails'
gem 'kaminari'
gem 'font-awesome-sass', '~> 6.0'
# Loads .env in every environment (production reads it from Capistrano's shared/.env)
gem 'dotenv-rails'
gem 'rqrcode'

#home content
gem 'redcarpet'
gem 'devise'
gem 'omniauth'
gem 'cancancan'
gem 'carrierwave'
# Google Cloud Storage for uploads (optional; see lib/cloud_storage.rb)
gem "google-cloud-storage", "~> 1.47", require: false
gem "fog-google", "~> 1.26", require: false
gem 'mini_magick'
gem 'wysihtml5-rails'

gem 'prawn'
gem 'prawn-table'
gem 'fastimage'
gem 'digest'
gem 'geocoder'
gem 'recaptcha'

group :development do
  gem 'capistrano', '~> 3.17'
  gem 'capistrano-rails', '~> 1.6'
  gem 'capistrano-bundler', '~> 2.0'
  gem 'capistrano-rbenv', '~> 2.2'
  gem 'capistrano3-puma', github: "seuros/capistrano-puma"
  gem 'letter_opener'
  gem 'letter_opener_web'
  gem "railroady", "~> 1.6"
end
gem 'whenever', require: false


# Use Redis adapter to run Action Cable in production
# gem "redis", ">= 4.0.1"

# Use Kredis to get higher-level data types in Redis [https://github.com/rails/kredis]
# gem "kredis"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
gem "image_processing", "~> 2.0"

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
end

group :test do
  # Use system testing [https://guides.rubyonrails.org/testing.html#system-testing]
  gem "capybara"
  gem "selenium-webdriver"
end
