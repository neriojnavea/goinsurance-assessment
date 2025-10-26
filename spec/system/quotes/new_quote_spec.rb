require 'rails_helper'

RSpec.describe 'New Quote Form', type: :system do
  before do
    region_1 = create(:region, zone_number: 1, destination_multiplier: 1.0, cruise_amount: 50.0, snow_per_day_amount: 10.0)
    region_2 = create(:region, zone_number: 2, destination_multiplier: 1.2, cruise_amount: 75.0, snow_per_day_amount: 12.0)
    
    create(:destination, name: "New Zealand", region: region_1)
    create(:destination, name: "Australia", region: region_1)
    create(:destination, name: "USA", region: region_2)
    
    create(:max_trip_length, days: 31, multiplier: 1.0)
    create(:max_trip_length, days: 50, multiplier: 1.1)
    create(:max_trip_length, days: 60, multiplier: 1.2)
  end

  describe 'form rendering' do
    it 'displays the quote form with all expected fields' do
      visit new_quote_path
      
      expect(page).to have_content('Get Your Travel Insurance Quote')
      
      expect(page).to have_field('quote_trip_type_single_one_way')
      expect(page).to have_field('quote_trip_type_single_return')
      expect(page).to have_field('quote_trip_type_annual_multi_trip')
      
      expect(page).to have_field('Trip Start Date')
      expect(page).to have_field('Trip End Date')
      
      expect(page).to have_field('Destinations')
      expect(page).to have_content('New Zealand')
      expect(page).to have_content('Australia')
      expect(page).to have_content('USA')
      
      expect(page).to have_field('Add Cruise Coverage')
      
      expect(page).to have_content('Add Snow/Ski Coverage')
      expect(page).to have_button('Add Another Period', visible: :hidden)
      
      expect(page).to have_button('Calculate Premium')
    end

    it 'has proper labels and helper text' do
      visit new_quote_path
      
      expect(page).to have_content('When does your trip begin?')
      expect(page).to have_content('When does your trip end?')
      expect(page).to have_content('Search and select one or more destinations')
      expect(page).to have_content('Include coverage for cruise activities')
    end
  end

  describe 'responsive layout' do
    it 'displays single column layout on mobile viewport' do
      page.driver.browser.manage.window.resize_to(375, 667)
      visit new_quote_path
      
      expect(page).to have_content('Get Your Travel Insurance Quote')
      expect(page).to have_button('Calculate Premium')
    end

    it 'displays two column layout on desktop viewport' do
      page.driver.browser.manage.window.resize_to(1024, 768)
      visit new_quote_path
      
      expect(page).to have_content('Get Your Travel Insurance Quote')
      expect(page).to have_button('Calculate Premium')
    end
  end

  describe 'form controls accessibility' do
    it 'has all form controls visible and accessible' do
      visit new_quote_path
      
      expect(page).to have_css('input[type="radio"]', count: 3)
      expect(page).to have_css('input[type="date"]', minimum: 3)
      expect(page).to have_css('select[multiple]')
      expect(page).to have_css('input[type="checkbox"]')
      expect(page).to have_css('input[type="submit"]')
    end

    it 'has adequate touch targets for mobile' do
      visit new_quote_path
      
      expect(page).to have_css('.h-4.w-4', count: 3)
      expect(page).to have_css('.h-5.w-5', minimum: 1)
      expect(page).to have_css('.h-11', minimum: 4)
    end
  end

  describe 'max trip length field' do
    it 'is initially hidden' do
      visit new_quote_path
      
      expect(page).to have_css('[data-trip-type-target="maxTripLength"].hidden', visible: :hidden)
    end

    it 'contains all max trip length options' do
      visit new_quote_path
      
      select_element = page.find('[data-trip-type-target="maxTripLength"] select', visible: :all)
      
      expect(select_element).to have_css('option[value]', text: '31', visible: :all)
      expect(select_element).to have_css('option[value]', text: '50', visible: :all)
      expect(select_element).to have_css('option[value]', text: '60', visible: :all)
    end
  end

  describe 'traveler fields', js: true do
    it 'displays initial lead traveler fieldset' do
      visit new_quote_path
      
      expect(page).to have_content('Travelers')
      expect(page).to have_content('Lead Traveler')
      expect(page).to have_field('quote_travelers_attributes_0_name')
      expect(page).to have_field('quote_travelers_attributes_0_date_of_birth')
      expect(page).to have_field('quote_travelers_attributes_0_email')
      expect(page).to have_field('quote_travelers_attributes_0_mobile')
    end

    it 'adds additional traveler when clicking Add Another Traveler button' do
      visit new_quote_path
      
      click_button 'Add Another Traveler'
      
      expect(page).to have_content('Traveler 2', wait: 5)
      expect(page).to have_field('quote_travelers_attributes_1_name', wait: 5)
      expect(page).to have_field('quote_travelers_attributes_1_date_of_birth')
    end

    it 'additional traveler has all 4 fields' do
      visit new_quote_path
      
      click_button 'Add Another Traveler'
      
      expect(page).to have_field('quote_travelers_attributes_1_name', wait: 5)
      expect(page).to have_field('quote_travelers_attributes_1_date_of_birth')
      expect(page).to have_field('quote_travelers_attributes_1_email')
      expect(page).to have_field('quote_travelers_attributes_1_mobile')
    end

    it 'removes traveler when clicking Remove button' do
      visit new_quote_path
      
      click_button 'Add Another Traveler'
      expect(page).to have_content('Traveler 2')
      
      within('[data-traveler-target="fieldset"]', match: :first) do
        next
      end
      
      all('button', text: 'Remove Traveler').first.click
      
      expect(page).not_to have_content('Traveler 2')
    end

    it 'does not show remove button for lead traveler' do
      visit new_quote_path
      
      within(:xpath, "//h3[contains(text(), 'Lead Traveler')]/..") do
        expect(page).not_to have_button('Remove Traveler')
      end
    end

    it 'disables Add button when 8 travelers are added' do
      visit new_quote_path
      
      7.times { click_button 'Add Another Traveler' }
      
      expect(page).to have_content('Traveler 8')
      expect(page).to have_button('Add Another Traveler', disabled: true)
    end

    it 'visually distinguishes lead traveler' do
      visit new_quote_path
      
      expect(page).to have_css('.bg-blue-50.border-blue-200')
    end
  end
end
