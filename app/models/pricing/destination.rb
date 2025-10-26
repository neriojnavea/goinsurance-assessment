module Pricing
  class Destination < ApplicationRecord
    belongs_to :region, class_name: "Pricing::Region"

    validates :name, presence: true, uniqueness: true
  end
end
