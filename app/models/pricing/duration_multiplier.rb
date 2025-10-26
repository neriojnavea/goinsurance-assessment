module Pricing
  class DurationMultiplier < ApplicationRecord
    validates :min_days, presence: true, numericality: { greater_than: 0 }
    validates :max_days, presence: true, numericality: { greater_than: 0 }
    validates :multiplier, presence: true, numericality: { greater_than: 0 }
    validate :max_days_greater_than_or_equal_to_min_days

    def self.for_days(days)
      where("min_days <= ? AND max_days >= ?", days, days).first
    end

    private

    def max_days_greater_than_or_equal_to_min_days
      return if max_days.blank? || min_days.blank?

      if max_days < min_days
        errors.add(:max_days, "must be greater than or equal to min_days")
      end
    end
  end
end
