require 'rails_helper'

RSpec.describe 'Pricing Models', type: :model do
  before(:each) do
    Pricing::Destination.delete_all
    Pricing::Region.delete_all
    Pricing::Base.delete_all
    Pricing::ExcessMultiplier.delete_all
    Pricing::AgeMultiplier.delete_all
    Pricing::DurationMultiplier.delete_all
    Pricing::TripType.delete_all
    Pricing::LevelOfCover.delete_all
    Pricing::MaxTripLength.delete_all
  end

  describe Pricing::Base do
    it 'creates valid base with amount' do
      base = create(:base, amount: 50.0)
      expect(base).to be_valid
      expect(base.amount).to eq(50.0)
    end
  end

  describe Pricing::ExcessMultiplier do
    it 'creates valid excess multiplier' do
      em = create(:excess_multiplier, amount: 100, multiplier: 0.9)
      expect(em).to be_valid
    end

    it 'finds by amount using scope' do
      em = create(:excess_multiplier, amount: 100, multiplier: 0.9)
      expect(Pricing::ExcessMultiplier.for_amount(100)).to eq(em)
    end
  end

  describe Pricing::AgeMultiplier do
    it 'creates valid age multiplier' do
      am = create(:age_multiplier, age: 30, multiplier: 1.0)
      expect(am).to be_valid
    end

    it 'finds by age using scope' do
      am = create(:age_multiplier, age: 30, multiplier: 1.0)
      expect(Pricing::AgeMultiplier.for_age(30)).to eq(am)
    end
  end

  describe Pricing::DurationMultiplier do
    it 'creates valid duration multiplier' do
      dm = create(:duration_multiplier, min_days: 1, max_days: 7, multiplier: 1.0)
      expect(dm).to be_valid
    end

    it 'finds by days using scope' do
      dm = create(:duration_multiplier, min_days: 1, max_days: 7, multiplier: 1.0)
      expect(Pricing::DurationMultiplier.for_days(5)).to eq(dm)
    end

    it 'validates max_days >= min_days' do
      dm = build(:duration_multiplier, min_days: 10, max_days: 5)
      expect(dm).not_to be_valid
    end
  end

  describe Pricing::Region do
    it 'creates valid region' do
      region = create(:region, zone_number: 1)
      expect(region).to be_valid
    end

    it 'has many destinations' do
      region = create(:region)
      destination = create(:destination, region: region)
      expect(region.destinations).to include(destination)
    end

    it 'finds by zone using scope' do
      region = create(:region, zone_number: 1)
      expect(Pricing::Region.for_zone(1)).to eq(region)
    end
  end

  describe Pricing::Destination do
    it 'creates valid destination with region' do
      region = create(:region)
      dest = create(:destination, name: 'Australia', region: region)
      expect(dest).to be_valid
      expect(dest.region).to eq(region)
    end
  end

  describe Pricing::TripType do
    it 'creates valid trip type' do
      tt = create(:trip_type, name: 'single_return', multiplier: 1.0)
      expect(tt).to be_valid
    end

    it 'finds by name using scope' do
      tt = create(:trip_type, name: 'single_return', multiplier: 1.0)
      expect(Pricing::TripType.for_name('single_return')).to eq(tt)
    end
  end

  describe Pricing::LevelOfCover do
    it 'creates valid level of cover' do
      loc = create(:level_of_cover, name: 'basic', multiplier: 1.0)
      expect(loc).to be_valid
    end

    it 'finds by name using scope' do
      loc = create(:level_of_cover, name: 'basic', multiplier: 1.0)
      expect(Pricing::LevelOfCover.for_name('basic')).to eq(loc)
    end
  end

  describe Pricing::MaxTripLength do
    it 'creates valid max trip length' do
      mtl = create(:max_trip_length, days: 31, multiplier: 1.0)
      expect(mtl).to be_valid
    end

    it 'finds by days using scope' do
      mtl = create(:max_trip_length, days: 31, multiplier: 1.0)
      expect(Pricing::MaxTripLength.for_days(31)).to eq(mtl)
    end
  end
end
