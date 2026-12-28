require "rails_helper"

RSpec.describe "Homes", type: :request do
  homes = { "pt-BR" => "/", "en" => "/en", "es" => "/es" }

  homes.each do |locale, path|
    describe "GET #{path}" do
      before { get path }

      it "renders the localized home page" do
        expect(response).to have_http_status(:ok)
        expect(html).to have_css("html[lang='#{locale}']")
        expect(html).to have_css("title", text: I18n.t("seo.home.title", locale: locale), visible: :all)
        expect(html).to have_css("h1", count: 1)
        expect(html).to have_css("section#precos .plan-name", count: 2)
        expect(html).to have_css("section#precos .plan-card", count: 8, visible: :all)
        expect(html).to have_css("section#precos .plan-card .check-list", count: 8, visible: :all)
        expect(html).to have_css("link[rel=canonical][href='https://datacenso.ai#{path}']", visible: :all)
        expect(html).to have_css("link[rel=alternate][hreflang]", count: 4, visible: :all)
        expect(html).to have_css(".mega-language a[hreflang]", count: 3, visible: :all)
        expect(html).to have_css(".mega-language a[aria-current=true][hreflang='#{locale}']", visible: :all)
      end

      it "exposes organization, website and software structured data" do
        types = json_ld.fetch("@graph").pluck("@type")

        expect(types).to eq(%w[ Organization WebSite SoftwareApplication ])
      end
    end
  end

  describe "GET /" do
    it "keeps element ids unique" do
      get "/"

      ids = html.all("[id]", visible: :all).map { |node| node[:id] }
      expect(ids.tally.select { |_, count| count > 1 }).to be_empty
    end

    it "uses the Render host for canonical and social tags" do
      host! "datacenso.onrender.com"
      get "/"

      expect(html).to have_css("link[rel=canonical][href='https://datacenso.onrender.com/']", visible: :all)
      expect(html).to have_css("meta[property='og:url'][content='https://datacenso.onrender.com/']", visible: :all)
      expect(html).to have_css("meta[property='og:image'][content^='https://datacenso.onrender.com/']", visible: :all)
    end
  end
end
