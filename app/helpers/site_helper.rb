module SiteHelper
  LOCALE_KEYS = { "pt-BR": :pt, en: :en, es: :es }.freeze
  LOCALE_NAMES = { "pt-BR": "Português (Brasil)", en: "English", es: "Español" }.freeze
  LOCALE_SHORT = { "pt-BR": "PT", en: "EN", es: "ES" }.freeze
  PRODUCT_ICONS = {
    verify: "building-2", onboard: "list-checks", data: "database", documents: "file-text", risk: "gauge",
    compliance: "scale", monitor: "activity", graph: "network", workflows: "workflow"
  }.freeze

  def home_path(locale: I18n.locale, **options) = site_route(:home, locale, **options)
  def demo_path(locale: I18n.locale, **options) = site_route(:demo, locale, **options)
  def chat_path(locale: I18n.locale, **options) = site_route(:chat, locale, **options)

  def solution_path(key, locale: I18n.locale)
    site_route(:solution, locale, slug: I18n.t("solutions.#{key}.slug", locale: locale))
  end

  def product_path(key, locale: I18n.locale)
    site_route(:product, locale, slug: I18n.t("products.#{key}.slug", locale: locale))
  end

  # Splits a headline into one line per sentence.
  def headline(text)
    safe_join(text.split(/(?<=\.) /).map { |sentence| tag.span(sentence) }, " ")
  end

  def products = t("products")
  def solutions = t("solutions")

  def product_demo_component(key)
    ProductDemos::Modules.const_get("#{key.to_s.camelize}::Component")
  end

  # Path of the page being viewed in another language.
  def alternate_path(locale)
    case controller_name
    when "products" then product_path(@key, locale: locale)
    when "solutions" then solution_path(@key, locale: locale)
    when "demo_requests" then demo_path(locale: locale)
    else home_path(locale: locale)
    end
  end

  def site_url(path = "/") = "#{site_origin}#{path}"

  def structured_data
    organization_id = site_url("/#organization")
    website_id = site_url("/#website")
    {
      "@context": "https://schema.org",
      "@graph": [
        { "@type": "Organization", "@id": organization_id, name: "Datacenso.ai", url: site_url, logo: site_url("/icon.png"),
          description: t("seo.home.description") },
        { "@type": "WebSite", "@id": website_id, name: "Datacenso.ai", url: site_url(home_path),
          inLanguage: I18n.locale.to_s, publisher: { "@id": organization_id } },
        { "@type": "SoftwareApplication", name: "Datacenso.ai", url: site_url(home_path), applicationCategory: "BusinessApplication",
          operatingSystem: "Web", inLanguage: I18n.locale.to_s, description: t("seo.home.description"),
          featureList: products.values.pluck(:name), publisher: { "@id": organization_id } }
      ]
    }
  end

  private
    # The Render hostname is the live public origin until datacenso.ai resolves.
    def site_origin
      if request&.host&.end_with?(".onrender.com")
        "https://#{request.host_with_port}"
      else
        Rails.configuration.x.site_url
      end
    end

    def site_route(name, locale, **options)
      public_send("#{LOCALE_KEYS.fetch(locale.to_sym)}_#{name}_path", **options)
    end
end
