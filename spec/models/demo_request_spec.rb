require "rails_helper"

RSpec.describe DemoRequest, type: :model do
  subject(:demo_request) { build(:demo_request) }

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:company) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_length_of(:name).is_at_most(160) }
    it { is_expected.to validate_length_of(:company).is_at_most(160) }
    it { is_expected.to validate_length_of(:email).is_at_most(254) }
    it { is_expected.to validate_length_of(:message).is_at_most(2000) }
    it { is_expected.to validate_inclusion_of(:segment).in_array(DemoRequestOptions.segments) }
    it { is_expected.to validate_inclusion_of(:intent).in_array(DemoRequestOptions.intents) }
    it { is_expected.to allow_value("ana@empresa.com.br").for(:email) }
    it { is_expected.not_to allow_value("invalido").for(:email) }
  end

  describe "normalizations" do
    it "squishes the name and company" do
      demo_request.name = "  Ana   Lima "
      demo_request.company = "  Empresa   Teste "
      demo_request.validate

      expect(demo_request.name).to eq("Ana Lima")
      expect(demo_request.company).to eq("Empresa Teste")
    end

    it "strips and downcases the email" do
      demo_request.email = "  Ana@Empresa.com.br "
      demo_request.validate

      expect(demo_request.email).to eq("ana@empresa.com.br")
    end

    it "strips the message" do
      demo_request.message = "  Quero ver o produto.  "
      demo_request.validate

      expect(demo_request.message).to eq("Quero ver o produto.")
    end
  end
end
