# frozen_string_literal: true

require 'capybara/rspec'

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
  end
end

# Configure Capybara for Docker environment
Capybara.server_host = '0.0.0.0'
Capybara.server_port = 3000
Capybara.app_host = 'http://localhost:3000'
