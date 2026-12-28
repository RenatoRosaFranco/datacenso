require "rails_helper"

RSpec.describe "Google Analytics", type: :request do
  def with_tag_id(value)
    previous = ENV["GOOGLE_ANALYTICS_ID"]
    ENV["GOOGLE_ANALYTICS_ID"] = value
    yield
  ensure
    ENV["GOOGLE_ANALYTICS_ID"] = previous
  end

  it "omits the tag when the container id is absent" do
    with_tag_id(nil) do
      get "/"

      expect(html).to have_no_css("script[src*='googletagmanager.com/gtm.js']", visible: :all)
    end
  end

  it "omits the tag when the container id is not a GTM id" do
    with_tag_id("G-TEST1234") do
      get "/"

      expect(html).to have_no_css("script[src*='googletagmanager.com/gtm.js']", visible: :all)
    end
  end

  it "injects the Google tag on every page when the container id is set" do
    with_tag_id("GTM-TP7NM8WK") do
      get "/demonstracao"

      expect(html).to have_css(
        "script[src='https://www.googletagmanager.com/gtm.js?id=GTM-TP7NM8WK'][async]",
        visible: :all
      )
      expect(response.body).to include("window.dataLayer = window.dataLayer || [];")
      expect(response.body).to include("function gtag(){dataLayer.push(arguments);}")
      expect(response.body).to include('gtag("js", new Date());')
    end
  end
end
