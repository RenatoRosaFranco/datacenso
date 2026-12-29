require "rails_helper"

RSpec.describe "Rollbar test route", type: :request do
  it "is unavailable outside development" do
    get "/rollbar/test"

    expect(response).to have_http_status(:not_found)
  end
end
