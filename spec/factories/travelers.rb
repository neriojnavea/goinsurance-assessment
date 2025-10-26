FactoryBot.define do
  factory :traveler do
    association :quote
    name { 'John Doe' }
    date_of_birth { Time.zone.today - 30.years }
    age_at_quote { 30 }
    is_lead { false }
    email { 'john.doe@example.com' }
    mobile { '0412345678' }

    trait :lead do
      is_lead { true }
    end
  end
end
