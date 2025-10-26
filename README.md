# GO Insurance Calculator

Rails 8 application for travel insurance premium calculations.

## Docker Setup

### Prerequisites
- Docker Desktop installed and running
- Git

### Initial Setup
1. Clone the repository
2. Run: `docker-compose up`
3. In a new terminal: `docker-compose exec app ./bin/rails db:create db:migrate`
4. Access the app at <http://localhost:3000>

### Development Workflow
- **Start services**: `docker-compose up`
- **Stop services**: `docker-compose down`
- **Run Rails commands**: `docker-compose exec app ./bin/rails [command]`
- **Access Rails console**: `docker-compose exec app ./bin/rails console`
- **Run tests**: `docker-compose run --rm app ./bin/rails spec`
- **Run linter**: `docker-compose run --rm app bundle exec rubocop`
- **Auto-fix linter issues**: `docker-compose run --rm app bundle exec rubocop -A`

### Testing
- **Run all specs**: `docker-compose run --rm app ./bin/rails spec`
- **Run specific spec**: `docker-compose run --rm app ./bin/rails spec spec/models/example_spec.rb`
- **View coverage report**: Open `coverage/index.html` in browser after running specs
- **Coverage threshold**: 80% minimum (enforced by SimpleCov)

### Code Quality
- **RuboCop**: Lints Ruby code for style and best practices
- **SimpleCov**: Generates test coverage reports (80% minimum threshold)
- **FactoryBot**: Test data generation (use `create`, `build`, `build_stubbed` in specs)
- **Capybara**: System/integration testing with headless Chrome

### Troubleshooting
- **If port 3000 is in use**: Stop other Rails servers or change port in docker-compose.yml
- **If database connection fails**: Ensure PostgreSQL service is healthy (`docker-compose ps`)
- **To reset database**: `docker-compose down -v` (WARNING: deletes all data)
- **If bundle install fails**: Rebuild container with `docker-compose build app`

## Tech Stack

- Ruby 3.3.4
- Rails 8.0
- PostgreSQL 15
- Redis 7
- Hotwire (Turbo + Stimulus)
- Tailwind CSS
