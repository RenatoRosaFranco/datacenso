# frozen_string_literal: true

class RecaptchaSettings
  ACTION = "demo_request"
  DEFAULT_MINIMUM_SCORE = 0.5

  def self.enabled?
    Recaptcha.configuration.site_key.present? && Recaptcha.configuration.secret_key.present?
  end

  def self.minimum_score
    raw_score = ENV.fetch("RECAPTCHA_MIN_SCORE", DEFAULT_MINIMUM_SCORE.to_s).to_s.strip
    score = Float(raw_score, exception: false)
    return DEFAULT_MINIMUM_SCORE if score.nil?

    score.clamp(0.0, 1.0)
  end
end
