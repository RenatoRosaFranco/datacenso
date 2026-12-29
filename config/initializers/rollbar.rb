# frozen_string_literal: true

Rollbar.configure do |config|
  access_token = ENV["ROLLBAR_ACCESS_TOKEN"].to_s.strip

  config.access_token = access_token
  config.enabled = !Rails.env.test? && access_token.present?
  config.environment = ENV["ROLLBAR_ENV"].presence || Rails.env
  config.code_version = ENV["GIT_SHA"].presence || ENV["RENDER_GIT_COMMIT"].presence
  config.enable_rails_error_subscriber = false
  config.person_method = nil
  config.scrub_fields = (
    config.scrub_fields + %i[
      passwd password password_confirmation secret confirm_password secret_token
      token _key crypt salt certificate otp ssn cvv cvc email message messages
    ]
  ).uniq
  config.exception_level_filters.merge!(
    "ActionController::RoutingError" => "ignore",
    "AbstractController::ActionNotFound" => "ignore",
    "ActiveRecord::RecordNotFound" => "ignore"
  )
end
