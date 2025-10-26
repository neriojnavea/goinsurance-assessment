require 'rails_helper'

RSpec.describe Traveler, type: :model do
  describe 'associations' do
    it { should belong_to(:quote) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:date_of_birth) }
    it { should validate_presence_of(:age_at_quote) }
    it { should validate_numericality_of(:age_at_quote).is_greater_than_or_equal_to(0).is_less_than_or_equal_to(120).only_integer }
    it { should validate_presence_of(:email) }
    it { should validate_presence_of(:mobile) }
  end

  describe 'age validation' do
    it 'allows age 0' do
      traveler = build(:traveler, age_at_quote: 0)
      expect(traveler).to be_valid
    end

    it 'allows age 120' do
      traveler = build(:traveler, age_at_quote: 120)
      expect(traveler).to be_valid
    end

    it 'rejects age below 0' do
      traveler = build(:traveler, age_at_quote: -1)
      expect(traveler).not_to be_valid
    end

    it 'rejects age above 120' do
      traveler = build(:traveler, age_at_quote: 121)
      expect(traveler).not_to be_valid
    end
  end
end
