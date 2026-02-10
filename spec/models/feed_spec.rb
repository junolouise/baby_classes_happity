require "rails_helper"

RSpec.describe Feed do
  before { described_class.reload! }

  describe ".all" do
    it "returns 20 Activity objects" do
      expect(Feed.all.size).to eq(20)
      expect(Feed.all).to all(be_a(Activity))
    end

    it "memoizes the result" do
      first_call = Feed.all
      second_call = Feed.all
      expect(first_call).to equal(second_call)
    end
  end

  describe ".categories" do
    it "returns sorted unique categories" do
      categories = Feed.categories
      expect(categories).to eq(categories.sort)
      expect(categories.size).to eq(categories.uniq.size)
    end

    it "includes expected categories" do
      expect(Feed.categories).to include("Sensory & Movement", "Music & Play", "Creative Play")
    end
  end

  describe ".reload!" do
    it "clears the memoized data" do
      Feed.all
      Feed.reload!
      expect(Feed.instance_variable_get(:@activities)).to be_nil
    end
  end
end
