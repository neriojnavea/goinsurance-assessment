FactoryBot.define do
  factory :region, class: 'Pricing::Region' do
    sequence(:zone_number) { |n| n }
    destination_multiplier { 1.0 }
    cruise_amount { 50.0 }
    snow_per_day_amount { 25.0 }
  end
end
