# frozen_string_literal: true

class AgeValidator < ActiveModel::Validator
  def validate(record)
    return unless record.travelers.any?

    lead_traveler = record.travelers.find(&:is_lead)
    return unless lead_traveler

    case record.trip_type
    when Quote::SINGLE_ONE_WAY, Quote::SINGLE_RETURN
      validate_single_trip_age(record, lead_traveler)
    when Quote::ANNUAL_MULTI_TRIP
      validate_annual_trip_age(record)
    end
  end

  private

  def validate_single_trip_age(record, lead_traveler)
    if lead_traveler.age_at_quote.present? && lead_traveler.age_at_quote < 16
      record.errors.add(:base, "Lead traveler must be at least 16 years old for single trips")
    end
  end

  def validate_annual_trip_age(record)
    children_under_16 = record.travelers.select { |t| t.age_at_quote.present? && t.age_at_quote < 16 }

    if children_under_16.any?
      adults_21_plus = record.travelers.select { |t| t.age_at_quote.present? && t.age_at_quote >= 21 }

      if adults_21_plus.empty?
        record.errors.add(:base, "Annual multi-trip policies require at least one adult (21+) when traveling with children under 16")
      end
    end
  end
end
