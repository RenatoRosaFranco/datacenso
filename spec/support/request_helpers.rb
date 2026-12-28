module RequestHelpers
  def html
    Capybara.string(response.body)
  end

  def json_ld
    JSON.parse(html.find("script[type='application/ld+json']", visible: :all).text)
  end
end
