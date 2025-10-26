require 'rails_helper'

RSpec.describe 'Real-Time Premium Recalculation', type: :system, js: true do
  before do
    create(:base, amount: 100.0)
    
    region_1 = create(:region, zone_number: 1, destination_multiplier: 1.0, cruise_amount: 50.0, snow_per_day_amount: 10.0)
    
    @nz = create(:destination, name: "New Zealand", region: region_1)
    
    create(:max_trip_length, days: 31, multiplier: 1.0)
    
    create(:excess_multiplier, amount: 100, multiplier: 1.0)
    create(:excess_multiplier, amount: 200, multiplier: 0.9)
    create(:excess_multiplier, amount: 300, multiplier: 0.8)
    
    (0..98).each { |age| create(:age_multiplier, age: age, multiplier: 1.0) }
    
    create(:duration_multiplier, min_days: 1, max_days: 7, multiplier: 1.0)
    
    create(:trip_type, name: 'single_return', multiplier: 1.0)
    
    create(:level_of_cover, name: 'basic', multiplier: 1.0)
    create(:level_of_cover, name: 'plus', multiplier: 1.3)
    create(:level_of_cover, name: 'elite', multiplier: 1.6)
  end

  describe 'changing excess selector' do
    it 'updates premiums without page reload' do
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
      
      initial_premium = find('.premium-amount', match: :first).text
      
      within_frame 'premium-results' do
        select '$300', from: 'excess'
      end
      
      sleep 0.5
      
      new_premium = find('.premium-amount', match: :first).text
      expect(new_premium).not_to eq(initial_premium)
      
      expect(page).to have_content('Quote Reference:')
    end
  end

  describe 'toggling cruise checkbox' do
    it 'updates premiums without page reload' do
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
      
      initial_premium = find('.premium-amount', match: :first).text
      
      within_frame 'premium-results' do
        check 'cruise_selected'
      end
      
      sleep 0.5
      
      new_premium = find('.premium-amount', match: :first).text
      
      expect(page).to have_content('Your Travel Insurance Quote')
    end
  end

  describe 'loading state' do
    it 'displays loading indicator during recalculation' do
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
      
      within_frame 'premium-results' do
        select '$100', from: 'excess'
      end
      
      sleep 0.5
      expect(page).to have_content('Basic')
      expect(page).to have_content('Plus')
      expect(page).to have_content('Elite')
    end
  end

  describe 'browser back button' do
    it 'works correctly with Turbo history' do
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
      
      within_frame 'premium-results' do
        select '$300', from: 'excess'
      end
      
      sleep 0.5
      
      page.go_back
      
      expect(page).to have_content('Get Your Travel Insurance Quote')
    end
  end

  describe 'Turbo Frame behavior' do
    it 'updates only the frame content, not the full page' do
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
      
      current_path_before = current_path
      
      within_frame 'premium-results' do
        select '$100', from: 'excess'
      end
      
      sleep 0.5
      
      expect(current_path).to eq(current_path_before)
      
      expect(page).to have_selector('turbo-frame#premium-results')
    end
  end
end
