FactoryBot.define do
  factory :quote_destination do
    association :quote
    association :destination, factory: [:pricing_destination]
  end
end
