FactoryBot.define do
  factory :level_of_cover, class: 'Pricing::LevelOfCover' do
    sequence(:name) { |n| "Level #{n}" }
    multiplier { 1.0 }
  end
end
