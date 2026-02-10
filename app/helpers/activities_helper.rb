module ActivitiesHelper
  AGE_RANGES = {
    "0-6" => "0-6 months",
    "6-12" => "6-12 months", 
    "12-24" => "1-2 years",
    "24-36" => "2-3 years",
    "36-48" => "3-4 years",
    "48-60" => "4-5 years",
    "60+" => "5+ years"
  }.freeze

  def format_price(activity)
    if activity.free?
      "Free"
    else
      number_to_currency(activity.price, unit: "\u00A3")
    end
  end

  def format_next_date(activity)
    date = activity.next_date
    return "No upcoming dates" unless date

    date.strftime("%a %-d %b")
  end

  def availability_badge(activity)
    if activity.fully_booked?
      tag.span("Fully booked", class: "badge badge--full")
    elsif activity.low_availability?
      tag.span("Only #{activity.spaces_available} spaces left!", class: "badge badge--low")
    else
      tag.span("#{activity.spaces_available} spaces available", class: "badge badge--available")
    end
  end

  def member_badge
    tag.span(class: "member-badge", title: "Happity member") do
      tag.svg(xmlns: "http://www.w3.org/2000/svg", viewBox: "0 0 20 20", fill: "currentColor", width: "16", height: "16", aria: { hidden: true }) do
        tag.path(fill_rule: "evenodd", d: "M16.403 12.652a3 3 0 000-5.304 3 3 0 00-3.75-3.751 3 3 0 00-5.305 0 3 3 0 00-3.751 3.75 3 3 0 000 5.305 3 3 0 003.75 3.751 3 3 0 005.305 0 3 3 0 003.751-3.75zm-2.546-4.46a.75.75 0 00-1.214-.882l-3.483 4.79-1.88-1.88a.75.75 0 10-1.06 1.061l2.5 2.5a.75.75 0 001.137-.089l4-5.5z", clip_rule: "evenodd")
      end + " Verified"
    end
  end

  def age_range_display(range)
    AGE_RANGES[range] || range
  end
end
