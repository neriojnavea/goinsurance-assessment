# frozen_string_literal: true

class TripDurationValidator < ActiveModel::Validator
  MAX_SINGLE_TRIP_DAYS = 730
  MAX_SINGLE_ADVANCE_DAYS = 547
  MAX_ANNUAL_ADVANCE_DAYS = 365

  def validate(record)
    validate_start_date(record)
    validate_end_date(record) if record.trip_type.in?(Quote::SINGLE_TRIP_TYPES)
    validate_advance_booking(record)
  end

  private

  def validate_start_date(record)
    return unless record.start_date.present?

    if record.start_date < Time.zone.today
      record.errors.add(:start_date, "cannot be in the past")
    end
  end

  def validate_end_date(record)
    return unless record.start_date.present? && record.end_date.present?

    if record.end_date < record.start_date
      record.errors.add(:end_date, "must be on or after the start date")
    end

    duration_days = (record.end_date - record.start_date).to_i
    if duration_days > MAX_SINGLE_TRIP_DAYS
      record.errors.add(:end_date, "trip duration cannot exceed 2 years (#{MAX_SINGLE_TRIP_DAYS} days)")
    end
  end

  def validate_advance_booking(record)
    return unless record.start_date.present?

    days_in_advance = (record.start_date - Time.zone.today).to_i

    case record.trip_type
    when Quote::SINGLE_ONE_WAY, Quote::SINGLE_RETURN
      if days_in_advance > MAX_SINGLE_ADVANCE_DAYS
        record.errors.add(:start_date, "cannot be more than 18 months (#{MAX_SINGLE_ADVANCE_DAYS} days) in advance for single trips")
      end
    when Quote::ANNUAL_MULTI_TRIP
      if days_in_advance > MAX_ANNUAL_ADVANCE_DAYS
        record.errors.add(:start_date, "cannot be more than 1 year (#{MAX_ANNUAL_ADVANCE_DAYS} days) in advance for annual policies")
      end
    end
  end
end
