class ActivitiesController < ApplicationController
  AGE_RANGES = {
    "0-6" => [ 0, 6 ],
    "6-12" => [ 6, 12 ],
    "12-24" => [ 12, 24 ],
    "24-36" => [ 24, 36 ],
    "36-48" => [ 36, 48 ],
    "48-60" => [ 48, 60 ],
    "60+" => [ 60, Float::INFINITY ]
  }.freeze

  def index
    @total_count = Feed.all.size
    @categories = Feed.categories
    @activities = filter_activities(Feed.all)
    @activities = sort_activities(@activities)
  end

  private

  def filter_activities(activities)
    activities = filter_by_category(activities)
    activities = filter_by_age(activities)
    filter_by_price(activities)
  end

  def filter_by_category(activities)
    return activities if params[:category].blank?

    activities.select { |a| a.category == params[:category] }
  end

  def filter_by_age(activities)
    return activities if params[:age_range].blank?

    min_age, max_age = parse_age_range(params[:age_range])
    activities.select { |a| age_ranges_overlap?(a.min_age, a.max_age, min_age, max_age) }
  end

  def filter_by_price(activities)
    return activities if params[:max_price].blank?

    max = params[:max_price].to_f
    activities.select { |a| a.price <= max }
  end

  def sort_activities(activities)
    case params[:sort]
    when "price_asc"
      activities.sort_by(&:price)
    when "price_desc"
      activities.sort_by(&:price).reverse
    when "day"
      activities.sort_by(&:day_sort_order)
    when "name"
      activities.sort_by(&:class_name)
    else
      activities
    end
  end

  def parse_age_range(range)
    AGE_RANGES[range] || [ 0, Float::INFINITY ]
  end

  def age_ranges_overlap?(activity_min, activity_max, filter_min, filter_max)
    activity_min <= filter_max && activity_max >= filter_min
  end
end
