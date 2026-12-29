# frozen_string_literal: true

class ChatMessagesController < ApplicationController
  rate_limit to: 20, within: 10.minutes, only: :create, with: -> {
    render json: { error: t("chat.rate_limited") }, status: :too_many_requests
  }

  def create
    render json: { reply: OpenaiChat.reply(messages: conversation, locale: I18n.locale) }
  rescue OpenaiChat::Invalid
    render json: { error: t("chat.invalid") }, status: :unprocessable_entity
  rescue OpenaiChat::Unavailable
    render json: { error: t("chat.unavailable") }, status: :service_unavailable
  rescue OpenaiChat::Error
    render json: { error: t("chat.failed") }, status: :bad_gateway
  end

  private
    def conversation
      messages = params[:messages]
      raise OpenaiChat::Invalid unless messages.is_a?(Array)

      messages.map do |message|
        raise OpenaiChat::Invalid unless message.respond_to?(:[])

        { role: message[:role], content: message[:content] }
      end
    end
end
