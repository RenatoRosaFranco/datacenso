# frozen_string_literal: true

class Layout::GoogleAnalytics::Component < ApplicationComponent
  TAG_ID = /\AGTM-[A-Z0-9]+\z/

  def render?
    tag_id.match?(TAG_ID)
  end

  def tag_id
    ENV["GOOGLE_ANALYTICS_ID"].to_s.strip
  end

  def library_src
    "https://www.googletagmanager.com/gtm.js?id=#{tag_id}"
  end

  def setup_script
    <<~JS
      window.dataLayer = window.dataLayer || [];
      function gtag(){dataLayer.push(arguments);}
      gtag("js", new Date());
    JS
  end
end
