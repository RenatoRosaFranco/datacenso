require "rails_helper"

RSpec.describe ChatSettings, type: :model do
  def with_env(values)
    previous = values.keys.index_with { |key| ENV[key] }
    values.each { |key, value| ENV[key] = value }
    yield
  ensure
    previous.each { |key, value| ENV[key] = value }
  end

  describe ".enabled?" do
    it "is off when the API key is blank" do
      with_env("OPENAI_API_KEY" => "  ") do
        expect(described_class).not_to be_enabled
      end
    end

    it "is on when the API key is present" do
      with_env("OPENAI_API_KEY" => "sk-test") do
        expect(described_class).to be_enabled
      end
    end
  end

  describe ".model" do
    it "falls back to gpt-4o-mini" do
      with_env("OPENAI_MODEL" => "") do
        expect(described_class.model).to eq("gpt-4o-mini")
      end
    end
  end
end
