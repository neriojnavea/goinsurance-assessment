require 'rails_helper'

RSpec.describe "Split-screen quote layout", type: :system do
  before do
    create(:region, zone_number: 1)
    create(:max_trip_length, days: 31)
  end
  
  it "displays two-column layout on desktop" do
    visit new_quote_path
    
    page.driver.browser.manage.window.resize_to(1920, 1080)
    
    expect(page).to have_css('[role="form"]')
    expect(page).to have_css('[role="complementary"]')
    expect(page).to have_content('Premium Preview')
    expect(page).to have_content('Get Your Travel Insurance Quote')
  end
  
  it "displays stacked layout on mobile" do
    visit new_quote_path
    
    page.driver.browser.manage.window.resize_to(375, 667)
    
    expect(page).to have_css('[role="form"]')
    expect(page).to have_css('[role="complementary"]')
    
    form_element = page.find('[role="form"]')
    preview_element = page.find('[role="complementary"]')
    
    form_position = form_element.native.location.y
    preview_position = preview_element.native.location.y
    
    expect(form_position).to be < preview_position
  end
  
  it "maintains accessibility with ARIA roles" do
    visit new_quote_path
    
    expect(page).to have_css('[role="form"][aria-label="Quote request form"]')
    expect(page).to have_css('[role="complementary"][aria-label="Premium preview"]')
    
    expect(page).to have_css('h1', text: 'Get Your Travel Insurance Quote')
    expect(page).to have_css('h2', text: 'Premium Preview')
  end
end
