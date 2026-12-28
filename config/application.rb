require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Datacenso
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    config.i18n.load_path += Dir[root.join("config/locales/**/*.yml")]
    config.i18n.available_locales = [ :"pt-BR", :en, :es ]
    config.i18n.default_locale = :"pt-BR"

    # Canonical origin used by SEO tags, the sitemap and structured data.
    # On Render, RENDER_EXTERNAL_URL is the public service URL when SITE_URL is unset.
    config.x.site_url = [
      ENV["SITE_URL"].presence,
      ENV["RENDER_EXTERNAL_URL"].presence,
      "https://datacenso.ai"
    ].compact.first.chomp("/")

    config.generators do |g|
      g.test_framework :rspec,
        fixtures: false,
        view_specs: false,
        helper_specs: false,
        routing_specs: false
      g.factory_bot suffix: "factory"
    end

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
