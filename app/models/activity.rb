class Activity
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :class_name, :string
  attribute :provider_name, :string
  attribute :venue_name, :string
  attribute :venue_address, :string
  attribute :usual_day, :string
  attribute :start_time, :string
  attribute :end_time, :string
  attribute :dates_running
  attribute :price, :float
  attribute :category, :string
  attribute :provider_member, :boolean
  attribute :bookable, :boolean
  attribute :class_capacity, :integer
  attribute :spaces_available, :integer
  attribute :min_age, :integer
  attribute :max_age, :integer
  attribute :class_image, :string

  DAY_ORDER = %w[Monday Tuesday Wednesday Thursday Friday Saturday Sunday].freeze

  def age_range_text
    format_months(min_age) + " - " + format_months(max_age)
  end

  def next_date
    today = Date.today
    future = Array(dates_running).map { |d| Date.parse(d) }.select { |d| d >= today }.min
    future || Array(dates_running).map { |d| Date.parse(d) }.max
  end

  def fully_booked?
    spaces_available == 0
  end

  def free?
    price.nil? || price == 0
  end

  def low_availability?
    spaces_available.present? && spaces_available <= 3 && !fully_booked?
  end

  def day_sort_order
    DAY_ORDER.index(usual_day) || 7
  end

  private

  def format_months(months)
    if months < 12
      "#{months} months"
    elsif months < 24
      years = months / 12
      remaining = months % 12
      remaining > 0 ? "#{years} yr #{remaining} mo" : "#{years} year"
    else
      years = months / 12
      remaining = months % 12
      remaining > 0 ? "#{years} yrs #{remaining} mo" : "#{years} years"
    end
  end
end
