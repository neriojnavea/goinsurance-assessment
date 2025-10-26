require 'rails_helper'

RSpec.describe 'Premium Display', type: :system do
  before do
    create(:base, amount: 100.0)
    
    region_1 = create(:region, zone_number: 1, destination_multiplier: 1.0, cruise_amount: 50.0, snow_per_day_amount: 10.0)
    region_2 = create(:region, zone_number: 2, destination_multiplier: 1.2, cruise_amount: 75.0, snow_per_day_amount: 12.0)
    
    @nz = create(:destination, name: "New Zealand", region: region_1)
    @aus = create(:destination, name: "Australia", region: region_1)
    @usa = create(:destination, name: "USA", region: region_2)
    
    create(:max_trip_length, days: 31, multiplier: 1.0)
    create(:max_trip_length, days: 50, multiplier: 1.1)
    create(:max_trip_length, days: 60, multiplier: 1.2)
    
    create(:excess_multiplier, amount: 100, multiplier: 1.0)
    create(:excess_multiplier, amount: 200, multiplier: 0.9)
    create(:excess_multiplier, amount: 300, multiplier: 0.8)
    
    (0..30).each { |age| create(:age_multiplier, age: age, multiplier: 1.0) }
    (31..50).each { |age| create(:age_multiplier, age: age, multiplier: 1.2) }
    (51..70).each { |age| create(:age_multiplier, age: age, multiplier: 1.5) }
    (71..98).each { |age| create(:age_multiplier, age: age, multiplier: 2.0) }
    
    create(:duration_multiplier, min_days: 1, max_days: 7, multiplier: 1.0)
    create(:duration_multiplier, min_days: 8, max_days: 14, multiplier: 1.2)
    create(:duration_multiplier, min_days: 15, max_days: 30, multiplier: 1.5)
    create(:duration_multiplier, min_days: 31, max_days: 365, multiplier: 2.0)
    
    create(:trip_type, name: 'single_one_way', multiplier: 1.0)
    create(:trip_type, name: 'single_return', multiplier: 1.0)
    create(:trip_type, name: 'annual_multi_trip', multiplier: 1.5)
    
    create(:level_of_cover, name: 'basic', multiplier: 1.0)
    create(:level_of_cover, name: 'plus', multiplier: 1.3)
    create(:level_of_cover, name: 'elite', multiplier: 1.6)
  end

  describe 'complete quote-to-results workflow' do
    it 'displays three-tier premium results after quote submission' do
      visit new_quote_path
      
      choose 'Single Return'
      fill_in 'Trip Start Date', with: 1.month.from_now.to_date
      fill_in 'Trip End Date', with: (1.month.from_now + 7.days).to_date
      
      find('#quote_destination_ids', visible: false).find("option[value='#{@nz.id}']", visible: false).select_option
      
      within '[data-traveler-target="container"]' do
        fill_in 'Name', with: 'John Doe'
        fill_in 'Date of Birth', with: 30.years.ago.to_date
        fill_in 'Email', with: 'john@example.com'
        fill_in 'Mobile', with: '0412345678'
      end
      
      click_button 'Calculate Premium'
      
      expect(page).to have_content('Your Travel Insurance Quote')
      expect(page).to have_content('Quote Reference:')
      expect(page).to have_content(/QT-[A-Z0-9]{6}/)
      
      expect(page).to have_content('Basic')
      expect(page).to have_content('Plus')
      expect(page).to have_content('Elite')
      
      expect(page).to have_css('.premium-amount', count: 3)
      
      expect(page).to have_content('John Doe')
      expect(page).to have_content('Age: 30')
    end

    it 'displays cruise add-on cost when selected' do
      visit new_quote_path
      
      choose 'Single Return'
      fill_in 'Trip Start Date', with: 1.month.from_now.to_date
      fill_in 'Trip End Date', with: (1.month.from_now + 7.days).to_date
      
      find('#quote_destination_ids', visible: false).find("option[value='#{@nz.id}']", visible: false).select_option
      
      check 'Add Cruise Coverage'
      
      within '[data-traveler-target="container"]' do
        fill_in 'Name', with: 'John Doe'
        fill_in 'Date of Birth', with: 30.years.ago.to_date
        fill_in 'Email', with: 'john@example.com'
        fill_in 'Mobile', with: '0412345678'
      end
      
      click_button 'Calculate Premium'
      
      expect(page).to have_content('Cruise Add-on')
    end

    it 'displays quote reference prominently' do
      visit new_quote_path
      
      choose 'Single Return'
      fill_in 'Trip Start Date', with: 1.month.from_now.to_date
      fill_in 'Trip End Date', with: (1.month.from_now + 7.days).to_date
      
      find('#quote_destination_ids', visible: false).find("option[value='#{@nz.id}']", visible: false).select_option
      
      within '[data-traveler-target="container"]' do
        fill_in 'Name', with: 'John Doe'
        fill_in 'Date of Birth', with: 30.years.ago.to_date
        fill_in 'Email', with: 'john@example.com'
        fill_in 'Mobile', with: '0412345678'
      end
      
      click_button 'Calculate Premium'
      
      expect(page).to have_css('h1', text: 'Your Travel Insurance Quote')
      expect(page).to have_css('p', text: /Quote Reference:/)
      
      quote_ref = page.find('p', text: /Quote Reference:/).text
      expect(quote_ref).to match(/QT-[A-Z0-9]{6}/)
    end

    it 'displays controls section prepared for Turbo Frame' do
      visit new_quote_path
      
      choose 'Single Return'
      fill_in 'Trip Start Date', with: 1.month.from_now.to_date
      fill_in 'Trip End Date', with: (1.month.from_now + 7.days).to_date
      
      find('#quote_destination_ids', visible: false).find("option[value='#{@nz.id}']", visible: false).select_option
      
      within '[data-traveler-target="container"]' do
        fill_in 'Name', with: 'John Doe'
        fill_in 'Date of Birth', with: 30.years.ago.to_date
        fill_in 'Email', with: 'john@example.com'
        fill_in 'Mobile', with: '0412345678'
      end
      
      click_button 'Calculate Premium'
      
      expect(page).to have_content('Adjust Your Coverage')
      expect(page).to have_select('excess', selected: '$200')
      expect(page).to have_content('Note: Real-time recalculation will be available in the next update')
    end
  end

  describe 'responsive layout', js: true do
    it 'displays stacked cards on mobile viewport' do
      page.driver.browser.manage.window.resize_to(375, 667)
      
      visit new_quote_path
      
      choose 'Single Return'
      fill_in 'Trip Start Date', with: 1.month.from_now.to_date
      fill_in 'Trip End Date', with: (1.month.from_now + 7.days).to_date
      
      find('#quote_destination_ids', visible: false).find("option[value='#{@nz.id}']", visible: false).select_option
      
      within '[data-traveler-target="container"]' do
        fill_in 'Name', with: 'John Doe'
        fill_in 'Date of Birth', with: 30.years.ago.to_date
        fill_in 'Email', with: 'john@example.com'
        fill_in 'Mobile', with: '0412345678'
      end
      
      click_button 'Calculate Premium'
      
      expect(page).to have_content('Basic')
      expect(page).to have_content('Plus')
      expect(page).to have_content('Elite')
    end
  end

  describe 'error handling' do
    it 'redirects to new quote path when UUID not found' do
      visit quote_path('INVALID-UUID')
      
      expect(page).to have_current_path(new_quote_path)
    end
  end
end
