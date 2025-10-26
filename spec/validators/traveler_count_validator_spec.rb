require 'rails_helper'

RSpec.describe TravelerCountValidator do
  describe 'annual trip traveler count validation' do
    let(:quote) { build(:quote, trip_type: 'annual_multi_trip') }
    
    it 'is valid with 2 adults and 6 children' do
      adult1 = build(:traveler, :lead, age_at_quote: 30)
      adult2 = build(:traveler, age_at_quote: 25)
      children = 6.times.map { build(:traveler, age_at_quote: 10) }
      quote.travelers << [adult1, adult2] + children
      
      expect(quote).to be_valid
    end
    
    it 'is invalid with more than 2 adults' do
      adults = 3.times.map { |i| build(:traveler, is_lead: i.zero?, age_at_quote: 30) }
      quote.travelers << adults
      
      expect(quote).not_to be_valid
      expect(quote.errors[:base]).to include(/maximum of 2 adults/)
    end
    
    it 'is invalid with more than 6 children' do
      adult = build(:traveler, :lead, age_at_quote: 30)
      children = 7.times.map { build(:traveler, age_at_quote: 10) }
      quote.travelers << [adult] + children
      
      expect(quote).not_to be_valid
      expect(quote.errors[:base]).to include(/maximum of 6 children/)
    end
    
    it 'does not validate single trips' do
      quote = build(:quote, trip_type: 'single_return')
      adults = 8.times.map { |i| build(:traveler, is_lead: i.zero?, age_at_quote: 30) }
      quote.travelers << adults
      
      expect(quote.errors[:base]).not_to include(/maximum of 2 adults/)
    end
  end
end
