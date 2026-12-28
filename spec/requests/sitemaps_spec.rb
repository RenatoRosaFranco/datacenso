require "rails_helper"

RSpec.describe "Sitemaps", type: :request do
  describe "GET /sitemap.xml" do
    it "lists every page in every language" do
      get "/sitemap.xml"

      expect(response).to have_http_status(:ok)
      expect(Nokogiri::XML(response.body).css("loc").size).to eq(57)
      expect(response.body).to include("https://datacenso.ai/en/solutions/suppliers")
    end

    it "lists Render URLs when the request comes from onrender.com" do
      host! "datacenso.onrender.com"
      get "/sitemap.xml"

      expect(response.body).to include("https://datacenso.onrender.com/en/solutions/suppliers")
    end
  end

  describe "GET /robots.txt" do
    it "points the sitemap at the configured origin" do
      get "/robots.txt"

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/plain")
      expect(response.body).to include("Sitemap: https://datacenso.ai/sitemap.xml")
    end

    it "points the sitemap at the Render host" do
      host! "datacenso.onrender.com"
      get "/robots.txt"

      expect(response.body).to include("Sitemap: https://datacenso.onrender.com/sitemap.xml")
    end
  end
end
