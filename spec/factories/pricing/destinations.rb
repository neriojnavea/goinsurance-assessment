FactoryBot.define do
  factory :destination, class: 'Pricing::Destination' do
    sequence(:name) { |n| "Destination #{n}" }
    association :region, factory: :region
  end
end
