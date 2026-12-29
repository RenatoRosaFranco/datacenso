require "rails_helper"

RSpec.describe "Rollbar configuration" do
  it "stays disabled in the test environment" do
    expect(Rollbar.configuration.enabled).to be(false)
  end

  it "reports through the Rails error subscriber" do
    expect(Rollbar.configuration.enable_rails_error_subscriber).to be(true)
  end

  it "ignores missing pages so expected 404s stay out of Rollbar" do
    filters = Rollbar.configuration.exception_level_filters

    expect(filters["ActionController::RoutingError"]).to eq("ignore")
    expect(filters["AbstractController::ActionNotFound"]).to eq("ignore")
    expect(filters["ActiveRecord::RecordNotFound"]).to eq("ignore")
  end

  it "scrubs contact and secret fields from payloads" do
    expect(Rollbar.configuration.scrub_fields).to include(:email, :token, :password)
  end

  it "does not look up a signed-in user" do
    expect(Rollbar.configuration.person_method).to be_nil
  end
end
