class Traveler < ApplicationRecord
  belongs_to :quote

  validates :name, presence: true
  validates :date_of_birth, presence: true
  validates :age_at_quote, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 120, only_integer: true }
  validates :email, presence: true
  validates :mobile, presence: true
end
