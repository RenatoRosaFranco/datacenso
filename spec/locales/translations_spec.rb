require "rails_helper"

RSpec.describe "Translations" do
  def shape(node)
    case node
    when Hash then node.transform_values { |value| shape(value) }
    when Array then node.map { |value| shape(value) }
    end
  end

  def locale_content(locale)
    Dir[Rails.root.join("config/locales/#{locale}/*.yml")]
      .map { |file| YAML.load_file(file)[locale.to_s] }
      .reduce(:deep_merge)
  end

  it "keeps the same keys and list sizes in every locale" do
    shapes = I18n.available_locales.index_with { |locale| shape(locale_content(locale)) }

    I18n.available_locales.each do |locale|
      expect(shapes[locale]).to eq(shapes[:"pt-BR"])
    end
  end

  it "covers Brazil in Portuguese, English and Spanish for every component" do
    Dir[Rails.root.join("app/components/**/component.yml")].each do |file|
      languages = YAML.load_file(file).fetch("br")

      %w[ pt en es ].each do |language|
        expect(languages).to have_key(language)
      end

      expect(shape(languages["en"])).to eq(shape(languages["pt"]))
      expect(shape(languages["es"])).to eq(shape(languages["pt"]))
    end
  end
end
