module Pricing
  class ExcessMultiplier < ApplicationRecord
    validates :amount, presence: true, uniqueness: true, numericality: { greater_than_or_equal_to: 0 }
    validates :multiplier, presence: true, numericality: { greater_than: 0 }

    def self.for_amount(amount)
      find_by(amount: amount)
    end
  end
end
