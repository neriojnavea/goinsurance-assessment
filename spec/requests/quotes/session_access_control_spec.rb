require 'rails_helper'

RSpec.describe 'Quote Session Access Control', type: :request do
  let(:region) { create(:region, zone_number: 1, destination_multiplier: 1.0, cruise_amount: 50.0, snow_per_day_amount: 10.0) }
  let(:destination) { create(:destination, region: region) }
  
  before do
    create(:base, amount: 100.0)
    create(:max_trip_length, days: 31, multiplier: 1.0)
    create(:excess_multiplier, amount: 100, multiplier: 1.0)
    create(:excess_multiplier, amount: 200, multiplier: 0.9)
    create(:excess_multiplier, amount: 300, multiplier: 0.8)
    (0..98).each { |age| create(:age_multiplier, age: age, multiplier: 1.0) }
    create(:duration_multiplier, min_days: 1, max_days: 7, multiplier: 1.0)
    create(:duration_multiplier, min_days: 8, max_days: 14, multiplier: 1.2)
    create(:duration_multiplier, min_days: 15, max_days: 365, multiplier: 1.5)
    create(:trip_type, name: 'single_return', multiplier: 1.0)
    create(:level_of_cover, name: 'basic', multiplier: 1.0)
    create(:level_of_cover, name: 'plus', multiplier: 1.3)
    create(:level_of_cover, name: 'elite', multiplier: 1.6)
  end
  
  let(:valid_params) do
    {
      quote: {
        trip_type: Quote::SINGLE_RETURN,
        start_date: Date.tomorrow,
        end_date: Date.tomorrow + 7.days,
        cruise_selected: false,
        destination_ids: [destination.id],
        travelers_attributes: {
          '0' => {
            name: 'John Doe',
            date_of_birth: 30.years.ago.to_date,
            email: 'john@example.com',
            mobile: '0412345678',
            is_lead: true
          }
        }
      }
    }
  end
  
  describe 'GET /quotes/:uuid' do
    context 'with quote created in session' do
      it 'allows access to quote' do
        post quotes_path, params: valid_params
        quote_uuid = Quote.last.uuid
        
        get quote_path(quote_uuid)
        expect(response).to have_http_status(:success)
      end
    end
    
    context 'without quote in session' do
      it 'redirects to new quote path' do
        quote = create(:quote, :single_return)
        
        get quote_path(quote.uuid)
        expect(response).to redirect_to(new_quote_path)
      end
      
      it 'displays access denied message' do
        quote = create(:quote, :single_return)
        
        get quote_path(quote.uuid)
        expect(flash[:alert]).to eq('Quote not found or access denied')
      end
    end
  end
  
  describe 'multiple quotes per session' do
    it 'allows user to access all quotes they created' do
      post quotes_path, params: valid_params
      quote1_uuid = Quote.last.uuid
      
      post quotes_path, params: valid_params
      quote2_uuid = Quote.last.uuid
      
      get quote_path(quote1_uuid)
      expect(response).to have_http_status(:success)
      
      get quote_path(quote2_uuid)
      expect(response).to have_http_status(:success)
    end
    
    it 'prevents access to quotes from other sessions' do
      post quotes_path, params: valid_params
      quote1_uuid = Quote.last.uuid
      
      quote_not_in_session = create(:quote, :single_return)
      
      get quote_path(quote1_uuid)
      expect(response).to have_http_status(:success)
      
      get quote_path(quote_not_in_session.uuid)
      expect(response).to redirect_to(new_quote_path)
    end
  end
end
