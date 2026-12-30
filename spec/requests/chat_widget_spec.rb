require "rails_helper"

RSpec.describe "Chat widget", type: :request do
  def with_api_key(value)
    previous = ENV["OPENAI_API_KEY"]
    ENV["OPENAI_API_KEY"] = value
    yield
  ensure
    ENV["OPENAI_API_KEY"] = previous
  end

  it "renders the floating chat on the home page" do
    get "/"

    expect(html).to have_css(".chat-widget .chat-launcher[aria-label='Abrir chat']")
    expect(html).to have_css("#chat-panel[hidden]", visible: :all)
    expect(html).to have_css(".chat-widget[data-chat-url-value='/chat']")
    expect(html).to have_css(".chat-composer textarea#chat-input", visible: :all)
    expect(html).to have_css(".chat-composer .chat-send", visible: :all)
    expect(html).to have_css(".chat-header .chat-avatar .logo-mark", visible: :all)
    expect(html).to have_css(".chat-faqs .chat-faq", count: 5, visible: :all)
    expect(html).to have_css(".chat-faqs-track[data-chat-target='faqsTrack']", visible: :all)
    expect(html).to have_css(".chat-faq[data-action='chat#ask'][data-chat-question-param='Como funciona o KYB?']", visible: :all)
    expect(html).to have_css(".chat-widget[data-chat-typing-value='Datacenso está digitando']")
    expect(response.body).to include('data-chat-target="avatar"')
    expect(response.body).to include('class="chat-avatar"')
  end

  it "localizes the widget on the English and Spanish sites" do
    get "/en"
    expect(html).to have_css(".chat-launcher[aria-label='Open chat']")
    expect(html).to have_css(".chat-widget[data-chat-url-value='/en/chat']")
    expect(html).to have_css(".chat-faq", text: "How does KYB work?", visible: :all)

    get "/es"
    expect(html).to have_css(".chat-launcher[aria-label='Abrir chat']")
    expect(html).to have_css(".chat-widget[data-chat-url-value='/es/chat']")
  end

  it "returns the assistant reply" do
    allow(OpenaiChat).to receive(:reply).and_return("A Datacenso automatiza verificacoes KYB.")

    post "/chat", params: { messages: [ { role: "user", content: "O que voces fazem?" } ] }, as: :json

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq("reply" => "A Datacenso automatiza verificacoes KYB.")
  end

  it "rejects an empty conversation" do
    post "/chat", params: { messages: [] }, as: :json

    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.parsed_body["error"]).to eq(I18n.t("chat.invalid"))
  end

  it "accepts a follow-up after a long assistant reply" do
    response_ok = Net::HTTPOK.new("1.1", "200", "OK")
    allow(response_ok).to receive(:body).and_return({ choices: [ { message: { content: "Use o formulario em /demonstracao." } } ] }.to_json)
    allow(OpenaiChat).to receive(:request_completion).and_return(response_ok)

    with_api_key("sk-test") do
      post "/chat", params: {
        messages: [
          { role: "user", content: "O que a Datacenso faz?" },
          { role: "assistant", content: "a" * 1_200 },
          { role: "user", content: "Como agendar uma demonstracao?" }
        ]
      }, as: :json
    end

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq("reply" => "Use o formulario em /demonstracao.")
  end

  it "explains when the OpenAI key is missing" do
    with_api_key(nil) do
      post "/chat", params: { messages: [ { role: "user", content: "Oi" } ] }, as: :json

      expect(response).to have_http_status(:service_unavailable)
      expect(response.parsed_body["error"]).to eq(I18n.t("chat.unavailable"))
    end
  end
end
