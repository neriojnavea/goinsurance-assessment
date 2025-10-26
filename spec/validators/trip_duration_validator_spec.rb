require 'rails_helper'

RSpec.describe TripDurationValidator do
  describe 'start date validation' do
    it 'is invalid when start date is in the past' do
      quote = build(:quote, start_date: 1.day.ago.to_date)
      
      expect(quote).not_to be_valid
      expect(quote.errors[:start_date]).to include("cannot be in the past")
    end
    
    it 'is valid when start date is today' do
      quote = build(:quote, start_date: Date.today)
      
      expect(quote.errors[:start_date]).to be_empty
    end
  end
  
  describe 'end date validation' do
    it 'is invalid when end date is before start date' do
      quote = build(:quote, start_date: Date.today, end_date: Date.today - 1.day)
      
      expect(quote).not_to be_valid
      expect(quote.errors[:end_date]).to include("must be on or after the start date")
    end
    
    it 'is invalid when trip exceeds 2 years' do
      quote = build(:quote, trip_type: 'single_return', start_date: Date.today, end_date: Date.today + 731.days)
      
      expect(quote).not_to be_valid
      expect(quote.errors[:end_date]).to include(/cannot exceed 2 years/)
    end
  end
  
  describe 'advance booking validation' do
    it 'is invalid when single trip is booked more than 18 months in advance' do
      quote = build(:quote, trip_type: 'single_return', start_date: Time.zone.today + 548.days)
      quote.valid?
      
      expect(quote.errors[:start_date]).to include(/cannot be more than 18 months/)
    end
    
    it 'is invalid when annual trip is booked more than 1 year in advance' do
      quote = build(:quote, trip_type: 'annual_multi_trip', start_date: Time.zone.today + 366.days)
      quote.valid?
      
      expect(quote.errors[:start_date]).to include(/cannot be more than 1 year/)
    end
  end
end
