class ApplicationComponent < ViewComponent::Base
  DEFAULT_COUNTRY = "br"
  LANGUAGE_FOR_LOCALE = { "pt-BR": "pt", en: "en", es: "es" }.freeze

  class << self
    def current_country
      DEFAULT_COUNTRY
    end

    def copy(key = nil, country: current_country, locale: I18n.locale, **options)
      translate_copy(key, country:, locale:, **options)
    end

    def translations_for(country, locale)
      language = LANGUAGE_FOR_LOCALE.fetch(locale.to_sym)

      if Rails.application.config.enable_reloading
        load_translations(country, language)
      else
        (@translations ||= {})[[ country.to_s, language ]] ||= load_translations(country, language)
      end
    end

    # Country-structured sidecar files are not Rails I18n locale files.
    def __vc_build_i18n_backend
      self.__vc_i18n_backend = nil
    end

    private
      def translate_copy(key, country:, locale:, **options)
        translations = translations_for(country, locale)
        lookup = key.to_s.delete_prefix(".")
        value = lookup.present? ? translations.dig(*lookup.split(".")) : translations
        value = pluralize_translation(value, options[:count]) if options.key?(:count)

        if value.nil?
          raise I18n::MissingTranslationData.new(locale, [ name, country, lookup.presence ].compact.join("."))
        end

        return value unless value.is_a?(String)

        interpolations = options.except(:locale, :default)
        interpolations.any? ? I18n.interpolate(value, interpolations) : value
      end

      def pluralize_translation(value, count)
        return value unless value.is_a?(Hash)

        value[count.to_i == 1 ? "one" : "other"] || value
      end

      def load_translations(country, language)
        path = translations_path
        return {}.with_indifferent_access unless path&.exist?

        data = YAML.safe_load_file(path, permitted_classes: [ Symbol ], aliases: true) || {}
        country_data = data[country.to_s] || data[DEFAULT_COUNTRY] || {}
        language_data = country_data[language.to_s] || country_data["pt"] || {}
        language_data.with_indifferent_access
      end

      def translations_path
        Pathname(identifier).dirname.join("component.yml") if identifier
      end
  end

  def t(key = nil, **options)
    if key.nil? || key == "." || (key.is_a?(String) && key.start_with?("."))
      self.class.copy(key == "." ? nil : key, **options)
    else
      super
    end
  end

  def method_missing(name, ...)
    return helpers.public_send(name, ...) if helpers.respond_to?(name)

    super
  end

  def respond_to_missing?(name, include_private = false)
    helpers.respond_to?(name, include_private) || super
  end
end
