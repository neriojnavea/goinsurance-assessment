module Pricing
  class MaxTripLength < ApplicationRecord
    validates :days, presence: true, uniqueness: true, numericality: { greater_than: 0 }
    validates :multiplier, presence: true, numericality: { greater_than: 0 }

    def self.for_days(days)
      find_by(days: days)
    end
  end
end
