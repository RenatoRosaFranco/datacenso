# frozen_string_literal: true

class DemoRequest < ApplicationRecord
  # Normalizations
  normalizes :name, :company, with: ->(value) { value.squish }
  normalizes :email, with: ->(value) { value.strip.downcase }
  normalizes :message, with: ->(value) { value.strip }

  # Validations
  validates :name, :company, presence: true, length: { maximum: 160 }
  validates :email, presence: true, length: { maximum: 254 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :segment, inclusion: { in: DemoRequestOptions.segments }
  validates :intent, inclusion: { in: DemoRequestOptions.intents }
  validates :message, length: { maximum: 2000 }
end
