module Pricing
  class LevelOfCover < ApplicationRecord
    validates :name, presence: true, uniqueness: true
    validates :multiplier, presence: true, numericality: { greater_than: 0 }

    def self.for_name(name)
      find_by(name: name)
    end
  end
end
