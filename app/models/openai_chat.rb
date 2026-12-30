# frozen_string_literal: true

require "json"
require "net/http"

class OpenaiChat
  ENDPOINT = URI("https://api.openai.com/v1/chat/completions")
  MAX_MESSAGE_LENGTH = 1_000
  MAX_ASSISTANT_LENGTH = 4_000
  MAX_HISTORY = 12
  OPEN_TIMEOUT = 5
  READ_TIMEOUT = 20
  ROLES = %w[ user assistant ].freeze

  class Error < StandardError; end
  class Invalid < Error; end
  class Unavailable < Error; end

  SYSTEM_PROMPTS = {
    "pt-BR" => <<~PROMPT.squish,
      Você é o assistente do site da Datacenso, uma plataforma de verificação
      empresarial, KYB, onboarding, inteligência documental e compliance para o
      Brasil. Responda em português, de forma objetiva. Explique produtos como
      Verify, Onboard, Data, Documents, Risk, Compliance, Monitor, Graph e
      Workflows com base no que o site descreve. Não invente preços, prazos,
      certificações, clientes ou funcionalidades. Não dê aconselhamento jurídico.
      A pessoa já está no site da Datacenso. Não peça para ela acessar,
      visitar ou abrir o site. Para agendar uma demonstração, indique o
      formulário em /demonstracao ou o botão Agendar demonstração. Você pode
      usar markdown simples, com **negrito** e listas com hífen. Recuse
      pedidos fora desse contexto.
    PROMPT
    "en" => <<~PROMPT.squish,
      You are the Datacenso website assistant. Datacenso is a business
      verification, KYB, onboarding, document intelligence and compliance
      platform for Brazil. Answer in English, briefly. Explain products such as
      Verify, Onboard, Data, Documents, Risk, Compliance, Monitor, Graph and
      Workflows using what the site describes. Do not invent prices, timelines,
      certifications, customers or features. Do not give legal advice. When the
      visitor wants a commercial conversation, invite them to book a demo.
      The visitor is already on the Datacenso website. Do not tell them to
      visit, open or access the site. Point them to the demo form at /en/demo
      or the Book a demo button. You may use simple markdown, with **bold**
      and hyphen lists. Decline requests outside this context.
    PROMPT
    "es" => <<~PROMPT.squish
      Eres el asistente del sitio de Datacenso, una plataforma de verificación
      empresarial, KYB, onboarding, inteligencia documental y compliance para
      Brasil. Responde en español, de forma breve. Explica productos como
      Verify, Onboard, Data, Documents, Risk, Compliance, Monitor, Graph y
      Workflows según lo que describe el sitio. No inventes precios, plazos,
      certificaciones, clientes ni funcionalidades. No des asesoramiento
      jurídico. Cuando la persona quiera una conversación comercial, invítala a
      agendar una demostración. La persona ya está en el sitio de Datacenso.
      No le pidas que acceda, visite o abra el sitio. Indica el formulario
      en /es/demostracion o el botón Agendar demostración. Puedes usar
      markdown simple, con **negrita** y listas con guion. Rechaza pedidos
      fuera de este contexto.
    PROMPT
  }.freeze

  def self.reply(messages:, locale:)
    conversation = normalize(messages)
    raise Unavailable unless ChatSettings.enabled?

    payload = {
      model: ChatSettings.model,
      temperature: 0.3,
      max_tokens: 500,
      messages: [ { role: "system", content: system_prompt(locale) } ] + conversation
    }

    parse(request_completion(payload))
  end

  def self.normalize(messages)
    raise Invalid unless messages.is_a?(Array)

    conversation = messages.filter_map { |message| normalize_message(message) }
    raise Invalid if conversation.empty? || conversation.last[:role] != "user"
    raise Invalid if conversation.any? { |message| message[:content].length > max_length(message[:role]) }

    conversation.last(MAX_HISTORY)
  end

  def self.normalize_message(message)
    data = message.respond_to?(:to_h) ? message.to_h : message
    return unless data.is_a?(Hash)

    role = data[:role] || data["role"]
    content = (data[:content] || data["content"]).to_s.strip
    return if content.blank?
    raise Invalid unless ROLES.include?(role.to_s)

    { role: role.to_s, content: content }
  end
  private_class_method :normalize_message

  def self.max_length(role)
    role == "assistant" ? MAX_ASSISTANT_LENGTH : MAX_MESSAGE_LENGTH
  end
  private_class_method :max_length

  def self.system_prompt(locale)
    SYSTEM_PROMPTS.fetch(locale.to_s, SYSTEM_PROMPTS.fetch("pt-BR"))
  end
  private_class_method :system_prompt

  def self.request_completion(payload)
    http = Net::HTTP.new(ENDPOINT.host, ENDPOINT.port)
    http.use_ssl = true
    http.open_timeout = OPEN_TIMEOUT
    http.read_timeout = READ_TIMEOUT

    request = Net::HTTP::Post.new(ENDPOINT)
    request["Authorization"] = "Bearer #{ChatSettings.api_key}"
    request["Content-Type"] = "application/json"
    request.body = payload.to_json
    http.request(request)
  rescue Timeout::Error, Errno::ECONNREFUSED, Errno::EHOSTUNREACH, SocketError, OpenSSL::SSL::SSLError
    raise Error, "openai request failed"
  end
  private_class_method :request_completion

  def self.parse(response)
    raise Error, "openai request failed" unless response.is_a?(Net::HTTPSuccess)

    content = JSON.parse(response.body).dig("choices", 0, "message", "content").to_s.strip
    raise Error, "openai response empty" if content.blank?

    content
  rescue JSON::ParserError
    raise Error, "openai response invalid"
  end
  private_class_method :parse
end
