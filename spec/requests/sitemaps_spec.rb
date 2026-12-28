require "rails_helper"

RSpec.describe "Sitemaps", type: :request do
  describe "GET /sitemap.xml" do
    it "lists every page in every language" do
      get "/sitemap.xml"

      expect(response).to have_http_status(:ok)
      expect(Nokogiri::XML(response.body).css("loc").size).to eq(57)
      expect(response.body).to include("https://datacenso.ai/en/solutions/suppliers")
    end
  end
end
