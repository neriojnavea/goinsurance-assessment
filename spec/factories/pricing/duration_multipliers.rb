FactoryBot.define do
  factory :duration_multiplier, class: 'Pricing::DurationMultiplier' do
    min_days { 1 }
    max_days { 7 }
    multiplier { 1.0 }
  end
end
