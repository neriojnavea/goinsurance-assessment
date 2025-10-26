require 'rails_helper'

RSpec.describe Quote, type: :model do
  describe 'associations' do
    it { should have_many(:travelers).dependent(:destroy) }
    it { should have_many(:quote_destinations).dependent(:destroy) }
    it { should have_many(:destinations).through(:quote_destinations).class_name('Pricing::Destination') }
    it { should have_many(:snow_coverages).dependent(:destroy) }
    it { should belong_to(:max_trip_length).class_name('Pricing::MaxTripLength').optional }
  end

  describe 'validations' do
    it { should validate_presence_of(:trip_type) }
    it { should validate_presence_of(:start_date) }
    it { should validate_presence_of(:session_id) }
    it { should validate_inclusion_of(:trip_type).in_array(%w[single_one_way single_return annual_multi_trip]) }

    it 'validates end_date >= start_date' do
      quote = build(:quote, start_date: Time.zone.today, end_date: Time.zone.today - 1.day)
      expect(quote).not_to be_valid
      expect(quote.errors[:end_date]).to include('must be on or after the start date')
    end

    it 'allows end_date to be nil' do
      quote = build(:quote, :annual_multi_trip, start_date: Time.zone.today, end_date: nil)
      expect(quote).to be_valid
    end

    it 'allows end_date equal to start_date' do
      quote = build(:quote, start_date: Time.zone.today, end_date: Time.zone.today)
      expect(quote).to be_valid
    end
  end

  describe '#duration_in_days' do
    it 'calculates trip duration correctly' do
      quote = create(:quote, start_date: 1.month.from_now.to_date, end_date: 1.month.from_now.to_date + 9.days)
      expect(quote.duration_in_days).to eq(10)
    end

    it 'returns 1 for same day trip' do
      quote = create(:quote, start_date: 1.month.from_now.to_date, end_date: 1.month.from_now.to_date)
      expect(quote.duration_in_days).to eq(1)
    end

    it 'returns nil if end_date is nil' do
      quote = create(:quote, :annual_multi_trip, start_date: 1.month.from_now.to_date, end_date: nil)
      expect(quote.duration_in_days).to be_nil
    end
  end

  describe '#highest_region' do
    it 'returns maximum zone_number from selected destinations' do
      region1 = Pricing::Region.find_or_create_by!(zone_number: 1) { |r| r.destination_multiplier = 1.0; r.cruise_amount = 50.0; r.snow_per_day_amount = 30.0 }
      region2 = Pricing::Region.find_or_create_by!(zone_number: 3) { |r| r.destination_multiplier = 1.2; r.cruise_amount = 60.0; r.snow_per_day_amount = 35.0 }
      dest1 = create(:destination, region: region1)
      dest2 = create(:destination, region: region2)
      
      quote = build(:quote)
      quote.destinations = [dest1, dest2]
      quote.save!
      
      expect(quote.highest_region).to eq(3)
    end

    it 'returns nil if no destinations' do
      quote = build(:quote)
      quote.destinations = []
      quote.uuid = "QT-TEST01" # Set UUID manually since we're skipping validation
      quote.save(validate: false) # Skip validation to test the method
      expect(quote.highest_region).to be_nil
    end
  end
end
