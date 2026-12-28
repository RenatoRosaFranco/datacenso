require "rails_helper"

RSpec.describe DemoRequestOptions do
  describe ".intents" do
    it "lists the accepted contact intents" do
      expect(described_class.intents).to eq(%w[ demo specialist ])
    end
  end

  describe ".segments" do
    it "lists the accepted company segments" do
      expect(described_class.segments).to eq(
        %w[ fintechs banks marketplaces fidcs b2b suppliers payments insurers other ]
      )
    end
  end
end
