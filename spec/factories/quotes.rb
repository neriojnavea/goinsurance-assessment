FactoryBot.define do
  factory :quote do
    trip_type { 'single_return' }
    start_date { Time.zone.tomorrow }
    end_date { Time.zone.tomorrow + 7.days }
    cruise_selected { false }
    session_id { SecureRandom.hex(16) }
    
    after(:build) do |quote|
      if quote.destinations.empty?
        region = Pricing::Region.first || FactoryBot.create(:region, zone_number: 1)
        destination = Pricing::Destination.first || FactoryBot.create(:destination, region: region)
        quote.destinations << destination
      end
    end

    trait :single_one_way do
      trip_type { 'single_one_way' }
    end

    trait :single_return do
      trip_type { 'single_return' }
    end

    trait :annual_multi_trip do
      trip_type { 'annual_multi_trip' }
      end_date { nil }
      max_trip_length { Pricing::MaxTripLength.first || create(:max_trip_length) }
    end

    trait :with_cruise do
      cruise_selected { true }
    end
  end
end
