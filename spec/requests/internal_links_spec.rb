require "rails_helper"

RSpec.describe "Internal links", type: :request do
  homes = %w[ / /en /es ]

  def internal_links
    html.all("a[href]", visible: :all).map { |node| node[:href] }.select { |href| href.start_with?("/", "#") }
  end

  it "resolves every internal link and anchor" do
    pages = homes.flat_map do |home|
      get home
      [ home ] + internal_links.map { |href| href.split("#").first.presence || home }
    end.uniq

    ids = {}
    links = pages.flat_map do |page|
      get page
      expect(response).to have_http_status(:ok)
      ids[page.split("?").first] = html.all("[id]", visible: :all).map { |node| node[:id] }
      internal_links.map { |href| href.start_with?("#") ? "#{page.split("?").first}#{href}" : href }
    end

    links.uniq.each do |href|
      path, anchor = href.split("#")
      path = path.split("?").first

      expect(ids).to have_key(path)
      expect(ids[path]).to include(anchor) if anchor
    end
  end
end
