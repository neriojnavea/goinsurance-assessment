FactoryBot.define do
  factory :trip_type, class: 'Pricing::TripType' do
    sequence(:name) { |n| "Trip Type #{n}" }
    multiplier { 1.0 }
  end
end
