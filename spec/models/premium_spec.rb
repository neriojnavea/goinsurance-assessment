require "rails_helper"

RSpec.describe Premium do
  let(:base) { create(:base, amount: 100.0) }
  let(:excess_100) { create(:excess_multiplier, amount: 100, multiplier: 1.0) }
  let(:excess_200) { create(:excess_multiplier, amount: 200, multiplier: 0.9) }
  let(:excess_300) { create(:excess_multiplier, amount: 300, multiplier: 0.8) }
  let(:age_30) { create(:age_multiplier, age: 30, multiplier: 1.0) }
  let(:age_50) { create(:age_multiplier, age: 50, multiplier: 1.5) }
  let(:age_70) { create(:age_multiplier, age: 70, multiplier: 2.0) }
  let(:duration_7) { create(:duration_multiplier, min_days: 1, max_days: 10, multiplier: 1.0) }
  let(:duration_30) { create(:duration_multiplier, min_days: 11, max_days: 60, multiplier: 1.2) }
  let(:region_1) { create(:region, zone_number: 1, destination_multiplier: 1.0) }
  let(:region_3) { create(:region, zone_number: 3, destination_multiplier: 1.5) }
  let(:dest_nz) { create(:destination, name: "New Zealand", region: region_1) }
  let(:dest_usa) { create(:destination, name: "USA", region: region_3) }
  let(:trip_single_return) { create(:trip_type, name: "single_return", multiplier: 1.0) }
  let(:trip_annual) { create(:trip_type, name: "annual_multi_trip", multiplier: 0.8) }
  let(:basic_cover) { create(:level_of_cover, name: "basic", multiplier: 1.0) }
  let(:plus_cover) { create(:level_of_cover, name: "plus", multiplier: 1.3) }
  let(:elite_cover) { create(:level_of_cover, name: "elite", multiplier: 1.6) }
  let(:max_trip_31) { create(:max_trip_length, days: 31, multiplier: 1.0) }

  before do
    base
    excess_100
    excess_200
    excess_300
    age_30
    age_50
    age_70
    duration_7
    duration_30
    region_1
    region_3
    trip_single_return
    trip_annual
    basic_cover
    plus_cover
    elite_cover
    max_trip_31
  end

  describe "#to_money" do
    context "with single traveler" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz
        end
      end

      it "calculates correct premium for basic coverage with $200 excess" do
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(9000)
      end

      it "calculates correct premium for plus coverage with $100 excess" do
        premium = Premium.new(quote, "plus", 100)
        expect(premium.to_money.cents).to eq(13000)
      end

      it "calculates correct premium for elite coverage with $300 excess" do
        premium = Premium.new(quote, "elite", 300)
        expect(premium.to_money.cents).to eq(12800)
      end
    end

    context "with multiple travelers" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          create(:traveler, quote: q, age_at_quote: 50)
          q.destinations << dest_nz
        end
      end

      it "sums age multipliers (not averages)" do
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(22500)
      end

      it "handles 3 travelers" do
        create(:traveler, quote: quote, age_at_quote: 70)
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(40500)
      end
    end

    context "with different trip types" do
      let(:quote_return) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz
        end
      end

      let(:quote_annual) do
        create(:quote, :annual_multi_trip, trip_type: Quote::ANNUAL_MULTI_TRIP, start_date: Time.zone.today, end_date: nil, max_trip_length: max_trip_31).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz
        end
      end

      it "applies single_return multiplier" do
        premium = Premium.new(quote_return, "basic", 200)
        expect(premium.to_money.cents).to eq(9000)
      end
    end

    context "with higher region destinations" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_usa
        end
      end

      it "applies destination multiplier for highest region" do
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(13500)
      end
    end

    context "with longer duration" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 30.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz
        end
      end

      it "applies duration multiplier" do
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(10800)
      end
    end

    context "multiplier lookup verification" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz
        end
      end

      it "fetches base amount from database" do
        premium = Premium.new(quote, "basic", 200)
        expect(Pricing::Base).to receive(:first).and_call_original
        premium.to_money
      end

      it "fetches excess multiplier from database" do
        premium = Premium.new(quote, "basic", 200)
        expect(Pricing::ExcessMultiplier).to receive(:for_amount).with(200).and_call_original
        premium.to_money
      end

      it "fetches age multipliers from database" do
        premium = Premium.new(quote, "basic", 200)
        expect(Pricing::AgeMultiplier).to receive(:for_age).with(30).and_call_original
        premium.to_money
      end

      it "fetches duration multiplier from database" do
        premium = Premium.new(quote, "basic", 200)
        expect(Pricing::DurationMultiplier).to receive(:for_days).and_call_original
        premium.to_money
      end

      it "fetches destination multiplier from database" do
        premium = Premium.new(quote, "basic", 200)
        expect(Pricing::Region).to receive(:for_zone).and_call_original
        premium.to_money
      end

      it "fetches trip type multiplier from database" do
        premium = Premium.new(quote, "basic", 200)
        expect(Pricing::TripType).to receive(:for_name).with("single_return").and_call_original
        premium.to_money
      end

      it "fetches level of cover multiplier from database" do
        premium = Premium.new(quote, "basic", 200)
        expect(Pricing::LevelOfCover).to receive(:for_name).with("basic").and_call_original
        premium.to_money
      end
    end
  end

  describe "cruise add-on" do
    before do
      region_1.update!(cruise_amount: 50.0, snow_per_day_amount: 1.0)
    end

    let(:region_2_cruise) { create(:region, zone_number: 2, destination_multiplier: 1.2, cruise_amount: 75.0, snow_per_day_amount: 1.0) }
    let(:dest_nz_cruise) { create(:destination, name: "New Zealand Cruise", region: region_1) }
    let(:dest_asia_cruise) { create(:destination, name: "Asia Cruise", region: region_2_cruise) }

    context "when cruise not selected" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days, cruise_selected: false).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz_cruise
        end
      end

      it "does not add cruise cost to premium" do
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(9000)
      end
    end

    context "when cruise selected" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days, cruise_selected: true).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz_cruise
        end
      end

      it "adds cruise cost for single traveler" do
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(14000)
      end

      it "calculates cruise cost for multiple travelers" do
        create(:traveler, quote: quote, age_at_quote: 50)
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(32500)
      end

      it "uses highest region for cruise cost" do
        quote.destinations << dest_asia_cruise
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(18300)
      end
    end
  end

  describe "snow add-on" do
    before do
      region_1.update!(cruise_amount: 1.0, snow_per_day_amount: 10.0)
      region_3.update!(cruise_amount: 1.0, snow_per_day_amount: 15.0)
    end

    let(:dest_nz_snow) { create(:destination, name: "New Zealand Snow", region: region_1) }
    let(:dest_usa_snow) { create(:destination, name: "USA Snow", region: region_3) }

    context "when no snow coverages" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz_snow
        end
      end

      it "does not add snow cost to premium" do
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(9000)
      end
    end

    context "when snow coverages exist" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_nz_snow
        end
      end

      it "adds snow cost for single coverage period" do
        create(:snow_coverage, quote: quote, start_date: Time.zone.today, end_date: Time.zone.today + 2.days)
        quote.reload
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(12000)
      end

      it "sums multiple snow coverage periods" do
        create(:snow_coverage, quote: quote, start_date: Time.zone.today, end_date: Time.zone.today + 2.days)
        create(:snow_coverage, quote: quote, start_date: Time.zone.today + 5.days, end_date: Time.zone.today + 6.days)
        quote.reload
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(14000)
      end

      it "uses highest region for snow cost" do
        quote.destinations << dest_usa_snow
        create(:snow_coverage, quote: quote, start_date: Time.zone.today, end_date: Time.zone.today + 2.days)
        quote.reload
        premium = Premium.new(quote, "basic", 200)
        expect(premium.to_money.cents).to eq(18000)
      end
    end
  end

  describe "combined add-ons" do
    before do
      region_1.update!(cruise_amount: 50.0, snow_per_day_amount: 10.0)
    end

    let(:dest_with_both) { create(:destination, name: "New Zealand Combined", region: region_1) }

    let(:quote) do
      create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days, cruise_selected: true).tap do |q|
        create(:traveler, quote: q, age_at_quote: 30)
        q.destinations << dest_with_both
        create(:snow_coverage, quote: q, start_date: Time.zone.today, end_date: Time.zone.today + 2.days)
        q.reload
      end
    end

    it "includes both cruise and snow costs in total" do
      premium = Premium.new(quote, "basic", 200)
      expect(premium.to_money.cents).to eq(17000)
    end
  end

  describe "#breakdown" do
    before do
      region_1.update!(cruise_amount: 50.0, snow_per_day_amount: 10.0)
    end

    let(:dest_breakdown) { create(:destination, name: "New Zealand Breakdown", region: region_1) }

    context "with base premium only" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30, name: "John Doe")
          q.destinations << dest_breakdown
        end
      end

      it "returns breakdown with all required fields" do
        premium = Premium.new(quote, "basic", 200)
        breakdown = premium.breakdown

        expect(breakdown).to have_key(:base_premium)
        expect(breakdown).to have_key(:cruise_cost)
        expect(breakdown).to have_key(:snow_cost)
        expect(breakdown).to have_key(:total)
        expect(breakdown).to have_key(:per_traveler)
        expect(breakdown).to have_key(:multipliers)
      end

      it "calculates correct values" do
        premium = Premium.new(quote, "basic", 200)
        breakdown = premium.breakdown

        expect(breakdown[:base_premium]).to eq(90.0)
        expect(breakdown[:cruise_cost]).to eq(0)
        expect(breakdown[:snow_cost]).to eq(0)
        expect(breakdown[:total]).to eq(90.0)
      end

      it "includes per_traveler details" do
        premium = Premium.new(quote, "basic", 200)
        breakdown = premium.breakdown

        expect(breakdown[:per_traveler].length).to eq(1)
        traveler_detail = breakdown[:per_traveler].first
        expect(traveler_detail[:name]).to eq("John Doe")
        expect(traveler_detail[:age]).to eq(30)
        expect(traveler_detail[:age_multiplier]).to eq(1.0)
        expect(traveler_detail[:cost]).to eq(90.0)
      end

      it "includes multipliers" do
        premium = Premium.new(quote, "basic", 200)
        breakdown = premium.breakdown

        expect(breakdown[:multipliers][:base]).to eq(100.0)
        expect(breakdown[:multipliers][:excess]).to eq(0.9)
        expect(breakdown[:multipliers][:duration]).to eq(1.0)
        expect(breakdown[:multipliers][:destination]).to eq(1.0)
        expect(breakdown[:multipliers][:trip_type]).to eq(1.0)
        expect(breakdown[:multipliers][:level_of_cover]).to eq(1.0)
        expect(breakdown[:multipliers][:max_trip_length]).to eq(1.0)
      end
    end

    context "with cruise add-on" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days, cruise_selected: true).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_breakdown
        end
      end

      it "includes cruise cost in breakdown" do
        premium = Premium.new(quote, "basic", 200)
        breakdown = premium.breakdown

        expect(breakdown[:cruise_cost]).to eq(50.0)
        expect(breakdown[:total]).to eq(140.0)
      end
    end

    context "with snow add-on" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          q.destinations << dest_breakdown
          create(:snow_coverage, quote: q, start_date: Time.zone.today, end_date: Time.zone.today + 2.days)
          q.reload
        end
      end

      it "includes snow cost in breakdown" do
        premium = Premium.new(quote, "basic", 200)
        breakdown = premium.breakdown

        expect(breakdown[:snow_cost]).to eq(30.0)
        expect(breakdown[:total]).to eq(120.0)
      end
    end

    context "with both add-ons" do
      let(:quote) do
        create(:quote, trip_type: Quote::SINGLE_RETURN, start_date: Time.zone.today, end_date: Time.zone.today + 7.days, cruise_selected: true).tap do |q|
          create(:traveler, quote: q, age_at_quote: 30)
          create(:traveler, quote: q, age_at_quote: 50)
          q.destinations << dest_breakdown
          create(:snow_coverage, quote: q, start_date: Time.zone.today, end_date: Time.zone.today + 2.days)
          q.reload
        end
      end

      it "includes both add-ons and correct total" do
        premium = Premium.new(quote, "basic", 200)
        breakdown = premium.breakdown

        expect(breakdown[:base_premium]).to eq(225.0)
        expect(breakdown[:cruise_cost]).to eq(100.0)
        expect(breakdown[:snow_cost]).to eq(30.0)
        expect(breakdown[:total]).to eq(355.0)
      end

      it "includes correct per_traveler breakdown" do
        premium = Premium.new(quote, "basic", 200)
        breakdown = premium.breakdown

        expect(breakdown[:per_traveler].length).to eq(2)
        expect(breakdown[:per_traveler][0][:age_multiplier]).to eq(1.0)
        expect(breakdown[:per_traveler][1][:age_multiplier]).to eq(1.5)
      end
    end
  end
end
