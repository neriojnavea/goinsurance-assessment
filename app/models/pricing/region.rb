module Pricing
  class Region < ApplicationRecord
    has_many :destinations, class_name: "Pricing::Destination", foreign_key: "region_id"

    validates :zone_number, presence: true, uniqueness: true, numericality: { greater_than: 0, less_than_or_equal_to: 4 }
    validates :destination_multiplier, presence: true, numericality: { greater_than: 0 }
    validates :cruise_amount, presence: true, numericality: { greater_than: 0 }
    validates :snow_per_day_amount, presence: true, numericality: { greater_than: 0 }

    def self.for_zone(zone_number)
      find_by(zone_number: zone_number)
    end
  end
end
