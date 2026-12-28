require "rails_helper"

RSpec.describe Plan, type: :model do
  subject(:plan) { build(:plan) }

  describe ".modalities" do
    it "lists the catalog modalities" do
      expect(described_class.modalities).to eq(%w[ inicial pro ])
    end
  end

  describe ".periods" do
    it "lists the billing periods" do
      expect(described_class.periods).to eq(%w[ monthly quarterly semiannual annual ])
    end
  end

  describe ".for_catalog" do
    it "indexes catalog plans by modality and period" do
      inicial = create(:plan, modality: "inicial", period: "monthly")
      pro = create(:plan, :pro, period: "annual", price: 2490)
      create(:plan, modality: "enterprise", period: "monthly")

      catalog = described_class.for_catalog

      expect(catalog).to eq(
        [ "inicial", "monthly" ] => inicial,
        [ "pro", "annual" ] => pro
      )
    end
  end

  describe "database constraints" do
    it { is_expected.to have_db_index([ :modality, :period ]).unique }

    it "rejects a repeated modality and period pair" do
      create(:plan, modality: "inicial", period: "monthly")

      expect {
        create(:plan, modality: "inicial", period: "monthly")
      }.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end
end
