# frozen_string_literal: true

class TravelerCountValidator < ActiveModel::Validator
  MAX_ADULTS_ANNUAL = 2
  MAX_CHILDREN_ANNUAL = 6
  ADULT_AGE = 18

  def validate(record)
    return unless record.trip_type == Quote::ANNUAL_MULTI_TRIP
    return unless record.travelers.any?

    adults = record.travelers.select { |t| t.age_at_quote.present? && t.age_at_quote >= ADULT_AGE }
    children = record.travelers.select { |t| t.age_at_quote.present? && t.age_at_quote < ADULT_AGE }

    if adults.count > MAX_ADULTS_ANNUAL
      record.errors.add(:base, "Annual multi-trip policies allow a maximum of #{MAX_ADULTS_ANNUAL} adults (age #{ADULT_AGE}+)")
    end

    if children.count > MAX_CHILDREN_ANNUAL
      record.errors.add(:base, "Annual multi-trip policies allow a maximum of #{MAX_CHILDREN_ANNUAL} children (under age #{ADULT_AGE})")
    end
  end
end
