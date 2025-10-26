require 'csv'

# Seed configuration data from CSV files
puts "Seeding configuration data..."

ActiveRecord::Base.transaction do
  Pricing::Destination.delete_all
  puts "Importing base premium..."
  result = Import.csv('db/seeds/csv/base.csv', Pricing::Base)
  if result[:success]
    puts "  ✓ #{result[:message]}"
  else
    puts "  ✗ #{result[:message]}"
    raise "Failed to import base premium"
  end

  puts "Importing excess multipliers..."
  result = Import.csv('db/seeds/csv/excess_multipliers.csv', Pricing::ExcessMultiplier)
  if result[:success]
    puts "  ✓ #{result[:message]}"
  else
    puts "  ✗ #{result[:message]}"
    raise "Failed to import excess multipliers"
  end

  puts "Importing age multipliers..."
  result = Import.csv('db/seeds/csv/age_multipliers.csv', Pricing::AgeMultiplier)
  if result[:success]
    puts "  ✓ #{result[:message]}"
  else
    puts "  ✗ #{result[:message]}"
    raise "Failed to import age multipliers"
  end

  puts "Importing duration multipliers..."
  result = Import.csv('db/seeds/csv/duration_multipliers.csv', Pricing::DurationMultiplier)
  if result[:success]
    puts "  ✓ #{result[:message]}"
  else
    puts "  ✗ #{result[:message]}"
    raise "Failed to import duration multipliers"
  end

  puts "Importing regions..."
  result = Import.csv('db/seeds/csv/regions.csv', Pricing::Region)
  if result[:success]
    puts "  ✓ #{result[:message]}"
  else
    puts "  ✗ #{result[:message]}"
    raise "Failed to import regions"
  end

  puts "Importing destinations..."
  Pricing::Destination.delete_all
  destinations_imported = 0
  CSV.foreach('db/seeds/csv/destinations.csv', headers: true, col_sep: ';') do |row|
    zone_number = row['zone_number'].to_i
    region = Pricing::Region.find_by(zone_number: zone_number)
    unless region
      raise "Region with zone_number #{zone_number} not found"
    end
    Pricing::Destination.create!(name: row['name'], region_id: region.id)
    destinations_imported += 1
  end
  puts "  ✓ Imported #{destinations_imported} records"

  puts "Importing trip types..."
  result = Import.csv('db/seeds/csv/trip_types.csv', Pricing::TripType)
  if result[:success]
    puts "  ✓ #{result[:message]}"
  else
    puts "  ✗ #{result[:message]}"
    raise "Failed to import trip types"
  end

  puts "Importing level of covers..."
  result = Import.csv('db/seeds/csv/level_of_covers.csv', Pricing::LevelOfCover)
  if result[:success]
    puts "  ✓ #{result[:message]}"
  else
    puts "  ✗ #{result[:message]}"
    raise "Failed to import level of covers"
  end

  puts "Importing max trip lengths..."
  result = Import.csv('db/seeds/csv/max_trip_lengths.csv', Pricing::MaxTripLength)
  if result[:success]
    puts "  ✓ #{result[:message]}"
  else
    puts "  ✗ #{result[:message]}"
    raise "Failed to import max trip lengths"
  end

  puts "\n✓ Seeding complete! All configuration tables populated."
end
