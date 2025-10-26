FactoryBot.define do
  factory :snow_coverage do
    association :quote
    start_date { Time.zone.today }
    end_date { Time.zone.today + 3.days }
  end
end
