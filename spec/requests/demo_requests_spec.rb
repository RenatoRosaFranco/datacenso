require "rails_helper"

RSpec.describe "Demo requests", type: :request do
  let(:valid_params) do
    attributes_for(:demo_request).slice(:name, :email, :company, :segment, :intent, :message)
  end
  let(:recaptcha_token) { "a" * Recaptcha.configuration.response_minimum }

  describe "GET /demonstracao" do
    it "preselects segment and intent from the link" do
      get "/demonstracao", params: { segment: "fintechs", intent: "specialist" }

      expect(response).to have_http_status(:ok)
      expect(html).to have_css("option[selected][value=fintechs]")
      expect(html).to have_css(".intent-switch.segmented input[type=radio][value=specialist][checked]")
      expect(html).to have_css(".intent-switch label span", text: "Quero falar com um especialista")
    end

    it "renders the reCAPTCHA field when keys are configured" do
      Recaptcha.with_configuration(site_key: "site-key", secret_key: "secret-key", skip_verify_env: []) do
        get "/demonstracao"

        expect(html).to have_css("input[name='g-recaptcha-response-data[demo_request]']", visible: :hidden)
        expect(html).to have_css("script[src*='recaptcha']", visible: :all)
      end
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

    it "rejects a submission when reCAPTCHA verification fails" do
      Recaptcha.with_configuration(site_key: "site-key", secret_key: "secret-key", skip_verify_env: []) do
        expect {
          post "/demonstracao", params: { demo_request: valid_params }
        }.not_to change(DemoRequest, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(html).to have_css("[role=alert]", text: /confirmar o envio/)
      end
    end

    it "does not crash when RECAPTCHA_MIN_SCORE is invalid" do
      previous = ENV["RECAPTCHA_MIN_SCORE"]
      ENV["RECAPTCHA_MIN_SCORE"] = "no"

      Recaptcha.with_configuration(site_key: "site-key", secret_key: "secret-key", skip_verify_env: []) do
        expect {
          post "/demonstracao", params: { demo_request: valid_params }
        }.not_to change(DemoRequest, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(html).to have_css("[role=alert]", text: /confirmar o envio/)
      end
    ensure
      ENV["RECAPTCHA_MIN_SCORE"] = previous
    end

    it "stores a request after reCAPTCHA verification succeeds" do
      Recaptcha.with_configuration(site_key: "site-key", secret_key: "secret-key", skip_verify_env: []) do
        allow(Recaptcha).to receive(:api_verification_free).and_return(
          "success" => true,
          "score" => 0.9,
          "action" => "demo_request",
          "hostname" => "www.example.com"
        )

        expect {
          post "/demonstracao", params: {
            demo_request: valid_params,
            "g-recaptcha-response-data" => { "demo_request" => recaptcha_token }
          }
        }.to change(DemoRequest, :count).by(1)

        expect(response).to redirect_to("/demonstracao")
      end
    end
  end
end
