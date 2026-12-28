class DemoRequestsController < ApplicationController
  rate_limit to: 5, within: 1.minute, only: :create, with: -> { redirect_to helpers.demo_path, alert: t("demo_form.rate_limited") }

  def new
    @demo_request = DemoRequest.new(
      intent: params[:intent].presence_in(DemoRequestOptions.intents) || "demo",
      segment: params[:segment].presence_in(DemoRequestOptions.segments)
    )
  end

  def create
    @demo_request = DemoRequest.new(demo_request_params.merge(locale: I18n.locale))

    # Hidden field that only automated submissions fill in.
    if params[:website].present? || @demo_request.save
      redirect_to helpers.demo_path, notice: t("demo_form.success.title"), status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def demo_request_params
      params.expect(demo_request: [ :name, :email, :company, :segment, :message, :intent ])
    end
end
