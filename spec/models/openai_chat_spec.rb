require "rails_helper"

RSpec.describe OpenaiChat, type: :model do
  def with_api_key(value)
    previous = ENV["OPENAI_API_KEY"]
    ENV["OPENAI_API_KEY"] = value
    yield
  ensure
    ENV["OPENAI_API_KEY"] = previous
  end

  describe ".normalize" do
    it "keeps the latest user and assistant turns" do
      messages = [
        { role: "user", content: "O que e KYB?" },
        { role: "assistant", content: "KYB e a verificacao da empresa." },
        { role: "user", content: "Voces fazem onboarding?" }
      ]

      expect(described_class.normalize(messages).pluck(:content)).to eq(
        [ "O que e KYB?", "KYB e a verificacao da empresa.", "Voces fazem onboarding?" ]
      )
    end

    it "rejects a conversation that does not end with the visitor" do
      expect {
        described_class.normalize([ { role: "assistant", content: "Oi" } ])
      }.to raise_error(described_class::Invalid)
    end

    it "rejects a message that is too long" do
      expect {
        described_class.normalize([ { role: "user", content: "a" * 1_001 } ])
      }.to raise_error(described_class::Invalid)
    end

    it "keeps an assistant reply longer than the visitor limit" do
      messages = [
        { role: "user", content: "O que voces fazem?" },
        { role: "assistant", content: "a" * 1_200 },
        { role: "user", content: "Como agendar uma demonstracao?" }
      ]

      expect(described_class.normalize(messages).last[:content]).to eq("Como agendar uma demonstracao?")
    end
  end

  describe ".reply" do
    it "raises when the API key is missing" do
      with_api_key(nil) do
        expect {
          described_class.reply(messages: [ { role: "user", content: "Oi" } ], locale: "pt-BR")
        }.to raise_error(described_class::Unavailable)
      end
    end

    it "tells the assistant the visitor is already on the site" do
      prompt = described_class.send(:system_prompt, "pt-BR")

      expect(prompt).to include("/demonstracao")
      expect(prompt).to include("já está no site")
      expect(prompt).to include("**negrito**")
    end

    it "returns the assistant text from OpenAI" do
      response = Net::HTTPOK.new("1.1", "200", "OK")
      allow(response).to receive(:body).and_return({ choices: [ { message: { content: "Podemos ajudar no KYB." } } ] }.to_json)
      allow(described_class).to receive(:request_completion).and_return(response)

      with_api_key("sk-test") do
        reply = described_class.reply(messages: [ { role: "user", content: "O que voces fazem?" } ], locale: "pt-BR")

        expect(reply).to eq("Podemos ajudar no KYB.")
      end
    end
  end
end
