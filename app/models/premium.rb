class Premium
  attr_reader :quote, :level_of_cover, :excess_amount

  def initialize(quote, level_of_cover, excess_amount)
    @quote = quote
    @level_of_cover = level_of_cover
    @excess_amount = excess_amount
  end

  def to_money
    total = base_premium + cruise_cost + snow_cost
    Money.new((total * 100).to_i, "AUD")
  end

  def breakdown
    {
      base_premium: base_premium,
      cruise_cost: cruise_cost,
      snow_cost: snow_cost,
      total: base_premium + cruise_cost + snow_cost,
      per_traveler: per_traveler_breakdown,
      multipliers: multipliers_breakdown
    }
  end

  private

  def base_premium
    base_amount *
      excess_multiplier *
      age_multipliers_sum *
      duration_multiplier *
      destination_multiplier *
      trip_type_multiplier *
      level_of_cover_multiplier *
      max_trip_length_multiplier
  end

  def base_amount
    Pricing::Base.first.amount
  end

  def excess_multiplier
    Pricing::ExcessMultiplier.for_amount(excess_amount).multiplier
  end

  def age_multipliers_sum
    quote.travelers.sum do |traveler|
      Pricing::AgeMultiplier.for_age(traveler.age_at_quote).multiplier
    end
  end

  def duration_multiplier
    Pricing::DurationMultiplier.for_days(quote.duration_in_days).multiplier
  end

  def destination_multiplier
    Pricing::Region.for_zone(quote.highest_region).destination_multiplier
  end

  def trip_type_multiplier
    Pricing::TripType.for_name(quote.trip_type).multiplier
  end

  def level_of_cover_multiplier
    Pricing::LevelOfCover.for_name(level_of_cover).multiplier
  end

  def max_trip_length_multiplier
    return 1.0 unless quote.trip_type == Quote::ANNUAL_MULTI_TRIP

    quote.max_trip_length&.multiplier || 1.0
  end

  def cruise_cost
    return 0 unless quote.cruise_selected

    region = Pricing::Region.for_zone(quote.highest_region)
    quote.travelers.count * region.cruise_amount
  end

  def snow_cost
    return 0 unless quote.snow_coverages.any?

    region = Pricing::Region.for_zone(quote.highest_region)
    total_days = quote.snow_coverages.sum(&:days)
    total_days * region.snow_per_day_amount
  end

  def per_traveler_breakdown
    quote.travelers.map do |traveler|
      age_mult = Pricing::AgeMultiplier.for_age(traveler.age_at_quote).multiplier
      {
        traveler_id: traveler.id,
        name: traveler.name,
        age: traveler.age_at_quote,
        age_multiplier: age_mult,
        cost: base_amount * excess_multiplier * age_mult * duration_multiplier *
              destination_multiplier * trip_type_multiplier *
              level_of_cover_multiplier * max_trip_length_multiplier
      }
    end
  end

  def multipliers_breakdown
    {
      base: base_amount,
      excess: excess_multiplier,
      duration: duration_multiplier,
      destination: destination_multiplier,
      trip_type: trip_type_multiplier,
      level_of_cover: level_of_cover_multiplier,
      max_trip_length: max_trip_length_multiplier
    }
  end
end
