require "rails_helper"

RSpec.describe "Solutions", type: :request do
  describe "GET /solucoes/inexistente" do
    it "returns not found" do
      get "/solucoes/inexistente"

      expect(response).to have_http_status(:not_found)
    end
  end
end
