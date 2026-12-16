require_relative "boot"

require "rails/all"

# lib/ on the load path: Active Storage requires custom services by path
# (lib/active_storage/service/prefixed_gcs_service.rb), and CloudStorage is needed during boot.
$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Graduate
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.2

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks active_storage cloud_storage.rb])
    config.time_zone = 'Brasilia'
    config.i18n.default_locale = :'pt-BR'
    config.i18n.available_locales = [:'pt-BR', :en]
    config.i18n.fallbacks = [:'pt-BR', :en]
    config.base_url = if Rails.env.production?
      ENV.fetch("BASE_URL", "https://speck.app.br")
    else
      "http://localhost:3000"
    end

    config.action_dispatch.tld_length = 2

    # Bootstrap 5.3 still relies on Sass features that only go away in Dart Sass 3.0.
    # Remove these once it no longer does, to see the deprecations of our own styles again.
    config.sass.quiet_deps = true
    config.sass.silence_deprecations = ["import"]

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
