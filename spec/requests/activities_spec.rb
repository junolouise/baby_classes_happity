require "rails_helper"

RSpec.describe "Activities", type: :request do
  before { Feed.reload! }

  describe "GET /activities" do
    it "returns success" do
      get activities_path
      expect(response).to have_http_status(:success)
    end

    it "displays all 20 classes" do
      get activities_path
      expect(response.body).to include("Showing <strong>20</strong> of <strong>20</strong> classes")
    end

    it "renders class cards" do
      get activities_path
      expect(response.body).to include("Baby Sensory Play")
      expect(response.body).to include("Toddler Music &amp; Movement")
    end
  end

  describe "category filter" do
    it "filters by category" do
      get activities_path(category: "Sensory & Movement")
      expect(response.body).to include("Baby Sensory Play")
      expect(response.body).to include("Baby Music &amp; Sensory")
      expect(response.body).not_to include("Toddler Social Playgroup")
    end

    it "shows correct count" do
      get activities_path(category: "Sensory & Movement")
      expect(response.body).to include("Showing <strong>2</strong> of <strong>20</strong> classes")
    end
  end

  describe "age filter" do
    it "filters by age range 0-6 months" do
      get activities_path(age_range: "0-6")
      body = response.body
      expect(body).to include("Baby Sensory Play")
      expect(body).to include("Baby Massage &amp; Wellbeing")
      expect(body).not_to include("Preschool Science &amp; Discovery")
    end

    it "filters by age range 6-12 months" do
      get activities_path(age_range: "6-12")
      body = response.body
      expect(body).to include("Baby Sign Language")
      expect(body).to include("Baby Music &amp; Sensory")
      expect(body).not_to include("Preschool Art &amp; Creativity")
    end

    it "filters by age range 1-2 years" do
      get activities_path(age_range: "12-24")
      body = response.body
      expect(body).to include("Toddler Music &amp; Movement")
      expect(body).to include("Toddler Social Playgroup")
      expect(body).to include("Baby Sensory Play") # Overlaps at 12 months
      expect(body).not_to include("Preschool Art &amp; Creativity")
    end

    it "filters by age range 5+ years" do
      get activities_path(age_range: "60+")
      body = response.body
      expect(body).to include("Preschool Science &amp; Discovery")
      expect(body).to include("Preschool Outdoor Art")
      expect(body).not_to include("Baby Sensory Play")
    end
  end

  describe "price filter" do
    it "filters by max price" do
      get activities_path(max_price: "11")
      body = response.body
      expect(body).to include("Toddler Music &amp; Movement")
      expect(body).to include("Toddler Social Playgroup")
      expect(body).not_to include("Baby Massage &amp; Wellbeing")
    end
  end

  describe "combined filters" do
    it "narrows results with multiple filters" do
      get activities_path(category: "Music & Play", max_price: "11")
      body = response.body
      expect(body).to include("Toddler Music &amp; Movement")
      expect(body).not_to include("Baby and Toddler Movement")
    end
  end

  describe "sorting" do
    it "sorts by price ascending" do
      get activities_path(sort: "price_asc")
      body = response.body
      prices = body.scan(/class-card__price[^>]*>([^<]+)/).flatten
      amounts = prices.map { |p| p.gsub(/[^\d.]/, "").to_f }
      expect(amounts).to eq(amounts.sort)
    end

    it "sorts by price descending" do
      get activities_path(sort: "price_desc")
      body = response.body
      prices = body.scan(/class-card__price[^>]*>([^<]+)/).flatten
      amounts = prices.map { |p| p.gsub(/[^\d.]/, "").to_f }
      expect(amounts).to eq(amounts.sort.reverse)
    end

    it "sorts by name" do
      get activities_path(sort: "name")
      body = response.body
      names = body.scan(/class-card__title[^>]*>([^<]+)/).flatten
      expect(names).to eq(names.sort)
    end
  end

  describe "empty state" do
    it "shows empty state when no results match" do
      get activities_path(max_price: "1")
      expect(response.body).to include("No classes match your filters")
    end
  end

  describe "turbo frame" do
    it "responds to turbo frame requests" do
      get activities_path(category: "Sensory & Movement"),
          headers: { "Turbo-Frame" => "results" }
      expect(response).to have_http_status(:success)
    end
  end

  describe "root route" do
    it "renders activities index at root" do
      get root_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Classes in your area")
    end
  end
end
