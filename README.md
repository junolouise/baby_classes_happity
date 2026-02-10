# Happity - Classes for Babies & Toddlers

A Ruby on Rails application that helps parents find and filter baby and toddler classes in their area. The app features a mobile-first responsive design with advanced filtering capabilities.

## 🚀 Features

### Core Functionality
- **Browse Classes**: View available baby and toddler classes with detailed information
- **Advanced Filtering**: Filter by category, age range, and price
- **Smart Age Ranges**: User-friendly age group filtering (0-6 months, 6-12 months, 1-2 years, etc.)
- **Sorting Options**: Sort by price, day of week, or name
- **Mobile-First Design**: Optimized for mobile devices with responsive layout

### Technical Features
- **Hotwire Integration**: Smooth, SPA-like interactions without full page reloads
- **Turbo Frames**: Dynamic content updates for filtering and sorting
- **Stimulus Controllers**: Interactive JavaScript with clean, maintainable code
- **Progressive Web App**: PWA capabilities for mobile users
- **Accessibility**: WCAG-compliant form controls and semantic HTML

## 🛠 Tech Stack

- **Ruby**: 3.3.7
- **Rails**: 7.2.3
- **Frontend**: Hotwire, Turbo, Stimulus
- **Styling**: Custom CSS with CSS custom properties
- **Testing**: RSpec, Capybara
- **Data**: JSON-based activity feed (no database required)

## 📋 Prerequisites

- Ruby 3.3.7 or higher
- Node.js (for asset management)
- Bundler gem

## 🚀 Quick Start

### 1. Clone and Setup
```bash
git clone https://github.com/junolouise/baby_classes_happity.git
cd baby_classes_happity
```

### 2. Install Ruby Version
```bash
# Using asdf (recommended)
asdf install ruby 3.3.7
asdf local ruby 3.3.7

# Or using rbenv/rvm
rbenv install 3.3.7
rbenv local 3.3.7
```

### 3. Install Dependencies
```bash
gem install bundler
bundle install
```

### 4. Setup Database
```bash
rails db:create
rails db:migrate
```

### 5. Start the Server
```bash
rails server
```

Visit `http://localhost:3000` to view the application.

## 🧪 Testing

### Run All Tests
```bash
bundle exec rspec
```

### Run Specific Test Files
```bash
bundle exec rspec spec/requests/activities_spec.rb
bundle exec rspec spec/models/activity_spec.rb
```

### Run with Coverage
```bash
bundle exec rspec --format documentation
```

## 📱 Mobile Features

The application is designed mobile-first with:

- **Compact Filter Bar**: 2-column layout on mobile, 4-column on desktop
- **Touch-Friendly**: Large tap targets and appropriate spacing
- **Responsive Design**: Adapts seamlessly from mobile (320px) to desktop (1200px+)
- **Auto-Submit**: Filters auto-submit on desktop, manual submit on mobile

## 🔍 Filtering System

### Age Range Logic
The app uses intelligent overlap detection for age ranges:
- Activities appear if their age range overlaps with the selected filter
- Example: A 3-12 month activity appears in both "0-6 months" and "6-12 months" filters
- Boundary cases (exactly 12 months) are included in adjacent ranges

### Available Filters
- **Category**: Sensory & Movement, Music & Play, Learning & Creativity, etc.
- **Age Range**: 0-6 months, 6-12 months, 1-2 years, 2-3 years, 3-4 years, 4-5 years, 5+ years
- **Price**: Maximum price filter with decimal support
- **Sort**: Price (ascending/descending), Day of week, Name (A-Z)

## 🎨 Design System

### CSS Custom Properties
```css
--color-primary: #532494;
--color-secondary: #F72585;
--color-bg: #f8f7fa;
--space-sm: 0.5rem;
--space-md: 1rem;
--radius: 0.75rem;
```

### Responsive Breakpoints
- Mobile: < 480px (1-column filter layout)
- Tablet: 480px - 768px (2-column filter layout)
- Desktop: ≥ 768px (4-column filter layout)

## 📊 Data Structure

Activities are stored in `lib/data/classes.json` with the following structure:
```json
{
  "class_name": "Baby Sensory Play",
  "provider_name": "Little Learners",
  "venue_name": "Toddler Time Center",
  "min_age": 3,
  "max_age": 12,
  "price": 12.0,
  "category": "Sensory & Movement"
}
```

## 🔧 Development

### Code Quality Tools
```bash
# Run RuboCop for style checking
bundle exec rubocop

# Auto-fix RuboCop issues
bundle exec rubocop --autocorrect

# Run security scan
bundle exec brakeman
```

### JavaScript Controllers
Located in `app/javascript/controllers/`:
- `filter_controller.js`: Handles form submissions and debouncing
- `application.js`: Main Stimulus application entry point

### View Helpers
Located in `app/helpers/activities_helper.rb`:
- `age_range_display(range)`: Converts range codes to user-friendly labels
- `format_price(activity)`: Formats pricing with currency
- `availability_badge(activity)`: Generates availability status badges

## 🚀 Deployment

### Production Considerations
- Ensure Rails environment is set to `production`
- Precompile assets: `rails assets:precompile`
- Set up proper host configuration in `config/environments/production.rb`
- Configure PWA service worker for caching strategies

### Environment Variables
- `RAILS_ENV`: Set to `production` for production deployment
- `RAILS_MASTER_KEY`: Required for production credentials

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Run tests: `bundle exec rspec`
4. Check code style: `bundle exec rubocop`
5. Commit changes: `git commit -m 'Add amazing feature'`
6. Push to branch: `git push origin feature/amazing-feature`
7. Open a Pull Request

## 📝 License

This project is proprietary software. All rights reserved.

## 🆘 Support

For technical support or questions:
- Check the test suite for expected behavior
- Review the filtering logic in `ActivitiesController`
- Consult the design system in `application.css`

---

**Built with ❤️ for parents looking for the perfect classes for their little ones**
