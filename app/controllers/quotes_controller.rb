# frozen_string_literal: true

class QuotesController < ApplicationController
  before_action :verify_quote_access, only: [ :show ]

  def new
    @quote = Quote.new
    @destinations = Pricing::Destination.all.includes(:region).order(:name)
    @max_trip_lengths = Pricing::MaxTripLength.all.order(:days)
  end

  def create
    @quote = Quote.new(quote_params)
    session[:initialized] = true unless session[:initialized]
    @quote.session_id = session.id.to_s

    @quote.travelers.each do |traveler|
      if traveler.date_of_birth.present?
        traveler.age_at_quote = calculate_age(traveler.date_of_birth)
      end
    end

    if @quote.save
      session[:quote_uuids] ||= []
      session[:quote_uuids] << @quote.uuid
      session[:quote_uuid] = @quote.uuid

      session[:excess] = params[:quote][:excess]&.to_i || 200

      redirect_to quote_path(@quote.uuid), notice: "Quote created successfully"
    else
      @destinations = Pricing::Destination.all.includes(:region).order(:name)
      @max_trip_lengths = Pricing::MaxTripLength.all.order(:days)
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @quote = Quote.includes(:travelers, :destinations, :snow_coverages, :max_trip_length)
                  .find_by!(uuid: params[:uuid])

    @excess = session[:excess] || 200
    @cruise_selected = session[:cruise_selected] || @quote.cruise_selected

    @basic_premium = Premium.new(@quote, "basic", @excess)
    @plus_premium = Premium.new(@quote, "plus", @excess)
    @elite_premium = Premium.new(@quote, "elite", @excess)
  end

  def preview
    @excess = params[:quote][:excess]&.to_i || 200

    @quote = Quote.new(quote_params)
    @quote.assign_attributes(
      uuid: "PREVIEW",
      created_at: Time.current
    )

    if params[:quote][:destination_ids].present?
      destination_ids = params[:quote][:destination_ids].reject(&:blank?)
      @quote.destinations = Pricing::Destination.where(id: destination_ids).includes(:region)
    end

    @quote.travelers.each do |traveler|
      if traveler.date_of_birth.present?
        traveler.age_at_quote = calculate_age(traveler.date_of_birth)
      end
    end

    unless preview_ready?
      render partial: "quotes/preview_incomplete", locals: { quote: @quote }
      return
    end

    @cruise_selected = @quote.cruise_selected || false

    @basic_premium = Premium.new(@quote, "basic", @excess)
    @plus_premium = Premium.new(@quote, "plus", @excess)
    @elite_premium = Premium.new(@quote, "elite", @excess)

    render partial: "quotes/premium_preview", locals: {
      quote: @quote,
      basic_premium: @basic_premium,
      plus_premium: @plus_premium,
      elite_premium: @elite_premium,
      excess: @excess,
      cruise_selected: @cruise_selected
    }
  rescue StandardError => e
    Rails.logger.error("Preview calculation error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    render partial: "quotes/preview_error", status: :unprocessable_entity
  end

  private

  def quote_params
    params.require(:quote).permit(
      :trip_type,
      :start_date,
      :end_date,
      :max_trip_length_id,
      :cruise_selected,
      destination_ids: [],
      snow_coverages_attributes: [ :id, :start_date, :end_date, :_destroy ],
      travelers_attributes: [ :id, :name, :date_of_birth, :email, :mobile, :is_lead, :_destroy ]
    )
  end

  def calculate_age(date_of_birth)
    return nil unless date_of_birth

    today = Time.zone.today
    age = today.year - date_of_birth.year
    age -= 1 if today < date_of_birth + age.years
    age
  end

  def preview_ready?
    @quote.trip_type.present? &&
      @quote.start_date.present? &&
      (@quote.end_date.present? || @quote.trip_type == Quote::ANNUAL_MULTI_TRIP) &&
      @quote.destinations.any? &&
      @quote.travelers.any? { |t| t.name.present? && t.date_of_birth.present? }
  end

  def verify_quote_access
    session[:quote_uuids] ||= []

    unless session[:quote_uuids].include?(params[:uuid])
      Rails.logger.warn("Unauthorized quote access attempt: #{params[:uuid]} by session: #{session.id}")
      redirect_to new_quote_path, alert: "Quote not found or access denied"
    end
  end
end
