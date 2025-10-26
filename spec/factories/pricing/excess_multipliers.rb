FactoryBot.define do
  factory :excess_multiplier, class: 'Pricing::ExcessMultiplier' do
    sequence(:amount) { |n| n * 100 }
    multiplier { 1.0 }
  end
end
