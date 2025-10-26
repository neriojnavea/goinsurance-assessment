module Pricing
  class AgeMultiplier < ApplicationRecord
    validates :age, presence: true, uniqueness: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 120 }
    validates :multiplier, presence: true, numericality: { greater_than: 0 }

    def self.for_age(age)
      find_by(age: age)
    end
  end
end
