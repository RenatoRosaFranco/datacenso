class SeoController < ApplicationController
  def sitemap
    expires_in 1.hour, public: true
  end
end
