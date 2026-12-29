# frozen_string_literal: true

class ChatSettings
  DEFAULT_MODEL = "gpt-4o-mini"

  def self.enabled?
    api_key.present?
  end

  def self.api_key
    ENV["OPENAI_API_KEY"].to_s.strip
  end

  def self.model
    ENV["OPENAI_MODEL"].to_s.strip.presence || DEFAULT_MODEL
  end
end
