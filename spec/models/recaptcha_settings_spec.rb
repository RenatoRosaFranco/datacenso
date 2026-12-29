require "rails_helper"

RSpec.describe RecaptchaSettings, type: :model do
  def with_min_score(value)
    previous = ENV["RECAPTCHA_MIN_SCORE"]
    ENV["RECAPTCHA_MIN_SCORE"] = value
    yield
  ensure
    ENV["RECAPTCHA_MIN_SCORE"] = previous
  end

  describe ".minimum_score" do
    it "reads a numeric score from the environment" do
      with_min_score("0.7") do
        expect(described_class.minimum_score).to eq(0.7)
      end
    end

    it "falls back to the default when the score is not a number" do
      with_min_score("no") do
        expect(described_class.minimum_score).to eq(0.5)
      end
    end

    it "falls back to the default when the score is blank" do
      with_min_score("  ") do
        expect(described_class.minimum_score).to eq(0.5)
      end
    end

    it "clamps the score to the reCAPTCHA range" do
      with_min_score("1.8") do
        expect(described_class.minimum_score).to eq(1.0)
      end
    end
  end
end
