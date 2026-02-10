class Feed
  DATA_PATH = Rails.root.join("lib", "data", "classes.json")

  class << self
    def all
      @activities ||= load_activities
    end

    def categories
      all.map(&:category).uniq.sort
    end

    def reload!
      @activities = nil
    end

    private

    def load_activities
      json = JSON.parse(File.read(DATA_PATH))
      json.map { |attrs| Activity.new(attrs) }
    end
  end
end
