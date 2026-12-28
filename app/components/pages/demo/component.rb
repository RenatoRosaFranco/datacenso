class Pages::Demo::Component < ApplicationComponent
  def initialize(demo_request:, notice: nil, alert: nil)
    @demo_request = demo_request
    @notice = notice
    @alert = alert
  end

  def recaptcha_enabled?
    RecaptchaSettings.enabled?
  end
end
