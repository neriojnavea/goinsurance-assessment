require 'rails_helper'

RSpec.describe SnowCoverage, type: :model do
  describe 'associations' do
    it { should belong_to(:quote) }
  end

  describe 'validations' do
    it { should validate_presence_of(:start_date) }
    it { should validate_presence_of(:end_date) }

    it 'validates end_date >= start_date' do
      snow_coverage = build(:snow_coverage, start_date: Time.zone.today, end_date: Time.zone.today - 1.day)
      expect(snow_coverage).not_to be_valid
      expect(snow_coverage.errors[:end_date]).to include('must be on or after start date')
    end

    it 'allows end_date equal to start_date' do
      snow_coverage = build(:snow_coverage, start_date: Time.zone.today, end_date: Time.zone.today)
      expect(snow_coverage).to be_valid
    end
  end

  describe '#days' do
    it 'calculates duration correctly' do
      snow_coverage = create(:snow_coverage, start_date: Date.new(2025, 1, 1), end_date: Date.new(2025, 1, 5))
      expect(snow_coverage.days).to eq(5)
    end

    it 'returns 1 for same day coverage' do
      snow_coverage = create(:snow_coverage, start_date: Date.new(2025, 1, 1), end_date: Date.new(2025, 1, 1))
      expect(snow_coverage.days).to eq(1)
    end

    it 'returns nil if dates are missing' do
      snow_coverage = SnowCoverage.new
      expect(snow_coverage.days).to be_nil
    end
  end
end
