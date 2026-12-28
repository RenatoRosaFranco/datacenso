# frozen_string_literal: true

class RecaptchaSettings
  ACTION = "demo_request"

  def self.enabled?
    Recaptcha.configuration.site_key.present? && Recaptcha.configuration.secret_key.present?
  end

  def self.minimum_score
    Float(ENV.fetch("RECAPTCHA_MIN_SCORE", "0.5"))
  end
end
