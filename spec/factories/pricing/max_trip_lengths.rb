FactoryBot.define do
  factory :max_trip_length, class: 'Pricing::MaxTripLength' do
    sequence(:days) { |n| n * 7 }
    multiplier { 1.0 }
  end
end
