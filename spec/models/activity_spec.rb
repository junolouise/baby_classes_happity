require "rails_helper"

RSpec.describe Activity do
  let(:attrs) do
    {
      class_name: "Baby Sensory Play",
      provider_name: "Little Learners",
      venue_name: "Toddler Time Center",
      venue_address: "15 Baby Lane, Anytown, AB1 2CD",
      usual_day: "Monday",
      start_time: "10:00",
      end_time: "11:00",
      dates_running: [ "2025-07-07", "2025-07-14", "2025-07-21", "2025-07-28" ],
      price: 12.0,
      category: "Sensory & Movement",
      provider_member: true,
      bookable: true,
      class_capacity: 10,
      spaces_available: 6,
      min_age: 3,
      max_age: 12,
      class_image: "https://example.com/image.png"
    }
  end

  subject(:activity) { described_class.new(attrs) }

  describe "#age_range_text" do
    it "formats months for babies" do
      expect(activity.age_range_text).to eq("3 months - 1 year")
    end

    it "formats months for toddlers" do
      activity = described_class.new(attrs.merge(min_age: 18, max_age: 30))
      expect(activity.age_range_text).to eq("1 yr 6 mo - 2 yrs 6 mo")
    end

    it "formats exact years" do
      activity = described_class.new(attrs.merge(min_age: 24, max_age: 48))
      expect(activity.age_range_text).to eq("2 years - 4 years")
    end
  end

  describe "#next_date" do
    it "returns the nearest future date" do
      allow(Date).to receive(:today).and_return(Date.parse("2025-07-10"))
      expect(activity.next_date).to eq(Date.parse("2025-07-14"))
    end

    it "returns the latest date when all dates are past" do
      allow(Date).to receive(:today).and_return(Date.parse("2025-08-01"))
      expect(activity.next_date).to eq(Date.parse("2025-07-28"))
    end
  end

  describe "#fully_booked?" do
    it "returns true when no spaces" do
      activity = described_class.new(attrs.merge(spaces_available: 0))
      expect(activity).to be_fully_booked
    end

    it "returns false when spaces available" do
      expect(activity).not_to be_fully_booked
    end
  end

  describe "#free?" do
    it "returns true when price is zero" do
      activity = described_class.new(attrs.merge(price: 0))
      expect(activity).to be_free
    end

    it "returns false when price is set" do
      expect(activity).not_to be_free
    end
  end

  describe "#low_availability?" do
    it "returns true when 3 or fewer spaces" do
      activity = described_class.new(attrs.merge(spaces_available: 3))
      expect(activity).to be_low_availability
    end

    it "returns false when fully booked" do
      activity = described_class.new(attrs.merge(spaces_available: 0))
      expect(activity).not_to be_low_availability
    end

    it "returns false when plenty of spaces" do
      expect(activity).not_to be_low_availability
    end
  end

  describe "#day_sort_order" do
    it "returns 0 for Monday" do
      expect(activity.day_sort_order).to eq(0)
    end

    it "returns 6 for Sunday" do
      activity = described_class.new(attrs.merge(usual_day: "Sunday"))
      expect(activity.day_sort_order).to eq(6)
    end
  end
end
