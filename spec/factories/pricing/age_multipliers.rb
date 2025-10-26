FactoryBot.define do
  factory :age_multiplier, class: 'Pricing::AgeMultiplier' do
    sequence(:age) { |n| n }
    multiplier { 1.0 }
  end
end
