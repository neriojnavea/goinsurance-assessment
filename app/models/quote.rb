class Quote < ApplicationRecord
  SINGLE_ONE_WAY = "single_one_way"
  SINGLE_RETURN = "single_return"
  ANNUAL_MULTI_TRIP = "annual_multi_trip"

  TRIP_TYPES = [ SINGLE_ONE_WAY, SINGLE_RETURN, ANNUAL_MULTI_TRIP ].freeze
  SINGLE_TRIP_TYPES = [ SINGLE_ONE_WAY, SINGLE_RETURN ].freeze

  has_many :travelers, dependent: :destroy
  has_many :quote_destinations, dependent: :destroy
  has_many :destinations, through: :quote_destinations, class_name: "Pricing::Destination"
  has_many :snow_coverages, dependent: :destroy
  belongs_to :max_trip_length, class_name: "Pricing::MaxTripLength", optional: true

  accepts_nested_attributes_for :snow_coverages, allow_destroy: true
  accepts_nested_attributes_for :travelers, allow_destroy: true

  before_validation :generate_uuid, on: :create

  validates :trip_type, presence: true, inclusion: { in: TRIP_TYPES }
  validates :start_date, presence: true
  validates :session_id, presence: true
  validate :has_lead_traveler, if: -> { travelers.any? }
  validate :at_least_one_destination
  validate :snow_coverage_within_trip_dates
  validates :travelers, length: { minimum: 1, maximum: 8, message: "You can add a maximum of 8 travelers" }, if: -> { travelers.any? }

  validates_with AgeValidator
  validates_with TripDurationValidator
  validates_with TravelerCountValidator

  def duration_in_days
    return nil unless start_date && end_date

    (end_date - start_date).to_i + 1
  end

  def highest_region
    if new_record? && destinations.loaded?
      destinations.map { |d| d.region&.zone_number }.compact.max
    else
      destinations.joins(:region).maximum("regions.zone_number")
    end
  end

  private

  def generate_uuid
    return if uuid.present?

    loop do
      self.uuid = generate_short_uuid
      break unless Quote.exists?(uuid: uuid)
    end
  end

  def generate_short_uuid
    chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    "QT-" + 6.times.map { chars[rand(chars.length)] }.join
  end

  def has_lead_traveler
    errors.add(:travelers, "must include a lead traveler") unless travelers.any?(&:is_lead)
  end

  def at_least_one_destination
    if destinations.empty?
      errors.add(:base, "Please select at least one destination")
    end
  end

  def snow_coverage_within_trip_dates
    return unless start_date.present?

    snow_coverages.each do |coverage|
      next unless coverage.start_date.present? && coverage.end_date.present?

      if coverage.start_date < start_date
        errors.add(:base, "Snow coverage start date must be on or after trip start date")
      end

      if end_date.present? && coverage.end_date > end_date
        errors.add(:base, "Snow coverage end date must be on or before trip end date")
      end

      if coverage.end_date < coverage.start_date
        errors.add(:base, "Snow coverage end date must be on or after start date")
      end
    end
  end
end
