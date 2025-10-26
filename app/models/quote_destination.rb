class QuoteDestination < ApplicationRecord
  belongs_to :quote
  belongs_to :destination, class_name: "Pricing::Destination"
end
