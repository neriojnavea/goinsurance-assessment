require 'rails_helper'

RSpec.describe AgeValidator do
  let(:region) { Pricing::Region.find_or_create_by!(zone_number: 1) { |r| r.name = "Test Region" } }
  let(:destination) { Pricing::Destination.find_or_create_by!(name: "Test Destination", region: region) }
  let(:quote) { build(:quote, trip_type: 'single_return', destinations: [destination]) }
  
  describe 'single trip validation' do
    it 'is valid when lead traveler is 16 years old' do
      traveler = build(:traveler, :lead, date_of_birth: 16.years.ago.to_date, age_at_quote: 16)
      quote.travelers << traveler
      quote.valid?
      
      expect(quote.errors[:base]).not_to include(/Lead traveler must be at least 16/)
    end
    
    it 'is valid when lead traveler is over 16' do
      traveler = build(:traveler, :lead, date_of_birth: 30.years.ago.to_date, age_at_quote: 30)
      quote.travelers << traveler
      
      expect(quote).to be_valid
    end
    
    it 'is invalid when lead traveler is under 16' do
      traveler = build(:traveler, :lead, date_of_birth: 15.years.ago.to_date, age_at_quote: 15)
      quote.travelers << traveler
      
      expect(quote).not_to be_valid
      expect(quote.errors[:base]).to include("Lead traveler must be at least 16 years old for single trips")
    end
  end
  
  describe 'annual trip validation' do
    let(:quote) { build(:quote, trip_type: 'annual_multi_trip') }
    
    it 'is valid when all travelers are adults' do
      adult1 = build(:traveler, :lead, date_of_birth: 30.years.ago.to_date, age_at_quote: 30)
      adult2 = build(:traveler, date_of_birth: 25.years.ago.to_date, age_at_quote: 25)
      quote.travelers << [adult1, adult2]
      
      expect(quote).to be_valid
    end
    
    it 'is valid when child under 16 travels with adult 21+' do
      adult = build(:traveler, :lead, date_of_birth: 35.years.ago.to_date, age_at_quote: 35)
      child = build(:traveler, date_of_birth: 10.years.ago.to_date, age_at_quote: 10)
      quote.travelers << [adult, child]
      
      expect(quote).to be_valid
    end
    
    it 'is invalid when child under 16 has no adult 21+' do
      young_adult = build(:traveler, :lead, date_of_birth: 20.years.ago.to_date, age_at_quote: 20)
      child = build(:traveler, date_of_birth: 10.years.ago.to_date, age_at_quote: 10)
      quote.travelers << [young_adult, child]
      
      expect(quote).not_to be_valid
      expect(quote.errors[:base]).to include("Annual multi-trip policies require at least one adult (21+) when traveling with children under 16")
    end
  end
end
