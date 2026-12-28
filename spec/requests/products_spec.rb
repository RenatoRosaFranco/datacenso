require "rails_helper"

RSpec.describe "Products", type: :request do
  {
    "pt-BR" => "/produtos/graph",
    "en" => "/en/products/graph",
    "es" => "/es/productos/graph"
  }.each do |locale, path|
    describe "GET #{path}" do
      it "renders the localized product page" do
        get path

        expect(response).to have_http_status(:ok)
        expect(html).to have_css("html[lang='#{locale}']")
        expect(html).to have_css("h1", count: 1)
        expect(html).to have_css("link[rel=canonical][href='https://datacenso.ai#{path}']", visible: :all)
      end
    end
  end

  describe "GET /produtos/inexistente" do
    it "returns not found" do
      get "/produtos/inexistente"

      expect(response).to have_http_status(:not_found)
    end
  end
end
