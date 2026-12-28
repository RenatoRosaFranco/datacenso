require "rails_helper"

RSpec.describe "Demo requests", type: :request do
  let(:valid_params) do
    attributes_for(:demo_request).slice(:name, :email, :company, :segment, :intent, :message)
  end

  describe "GET /demonstracao" do
    it "preselects segment and intent from the link" do
      get "/demonstracao", params: { segment: "fintechs", intent: "specialist" }

      expect(response).to have_http_status(:ok)
      expect(html).to have_css("option[selected][value=fintechs]")
      expect(html).to have_css("input[type=radio][value=specialist][checked]")
    end
  end

  describe "POST /en/demo" do
    it "stores a valid request in the visitor language" do
      expect {
        post "/en/demo", params: { demo_request: valid_params.merge(name: " Ana  Lima ", email: "Ana@Empresa.com.br") }
      }.to change(DemoRequest, :count).by(1)

      expect(response).to redirect_to("/en/demo")
      follow_redirect!

      expect(html).to have_css("[role=status] h2", text: "Request received")
      expect(DemoRequest.last).to have_attributes(name: "Ana Lima", email: "ana@empresa.com.br", locale: "en")
    end
  end

  describe "POST /demonstracao" do
    it "shows errors next to the fields" do
      expect {
        post "/demonstracao", params: { demo_request: valid_params.merge(email: "invalido", name: "", segment: "") }
      }.not_to change(DemoRequest, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(html).to have_css("#email-error", text: /e-mail válido/)
      expect(html).to have_css("#name-error")
      expect(html).to have_css("#segment-error")
      expect(html).to have_css("input[aria-invalid=true][aria-describedby=email-error]")
    end

    it "ignores automated submissions without revealing it" do
      expect {
        post "/demonstracao", params: { demo_request: valid_params, website: "http://spam.test" }
      }.not_to change(DemoRequest, :count)

      expect(response).to redirect_to("/demonstracao")
    end
  end
end
