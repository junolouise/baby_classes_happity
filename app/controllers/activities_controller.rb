class ActivitiesController < ApplicationController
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
    return activities if params[:child_age].blank?

    age = params[:child_age].to_i
    activities.select { |a| a.min_age <= age && age <= a.max_age }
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
end
