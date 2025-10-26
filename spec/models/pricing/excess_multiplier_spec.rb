require 'rails_helper'

RSpec.describe Pricing::ExcessMultiplier, type: :model do
  describe '.for_amount' do
    let!(:excess_100) { create(:excess_multiplier, amount: 100, multiplier: 1.0) }
    let!(:excess_200) { create(:excess_multiplier, amount: 200, multiplier: 0.9) }
    let!(:excess_300) { create(:excess_multiplier, amount: 300, multiplier: 0.8) }

    it 'returns a single record, not a relation' do
      result = Pricing::ExcessMultiplier.for_amount(300)
      
      expect(result.multiplier).to eq(0.8)
    end

    it 'returns the correct excess multiplier for amount 100' do
      result = Pricing::ExcessMultiplier.for_amount(100)
      expect(result.multiplier).to eq(1.0)
    end

    it 'returns the correct excess multiplier for amount 200' do
      result = Pricing::ExcessMultiplier.for_amount(200)
      expect(result.multiplier).to eq(0.9)
    end

    it 'returns nil for non-existent amount' do
      result = Pricing::ExcessMultiplier.for_amount(999)
      expect(result).to be_nil
    end
  end
end
