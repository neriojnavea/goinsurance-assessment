require 'rails_helper'

RSpec.describe "Quotes", type: :request do
  describe "GET /quotes/new" do
    it "returns http success" do
      create(:region, zone_number: 1)
      create(:max_trip_length, days: 31)
      
      get new_quote_path
      expect(response).to have_http_status(:success)
    end
    
    it "renders split-screen layout" do
      create(:region, zone_number: 1)
      create(:max_trip_length, days: 31)
      
      get new_quote_path
      
      expect(response).to have_http_status(:success)
      expect(response.body).to include('grid grid-cols-1 lg:grid-cols-5')
      expect(response.body).to include('Premium Preview')
      expect(response.body).to include('role="form"')
      expect(response.body).to include('role="complementary"')
    end
  end

  describe "POST /quotes" do
    let(:region) { create(:region, zone_number: 1) }
    let(:destination) { create(:destination, region: region) }
    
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
    
    it "creates quote successfully and stores UUID in session" do
      post quotes_path, params: valid_params
      
      expect(Quote.count).to eq(1)
      expect(response).to redirect_to(quote_path(Quote.last.uuid))
      expect(session[:quote_uuid]).to be_present
      expect(session[:quote_uuid]).to eq(Quote.last.uuid)
      expect(session[:quote_uuid]).to match(/QT-[A-Z0-9]{6}/)
      expect(session[:quote_uuids]).to be_present
      expect(session[:quote_uuids]).to include(Quote.last.uuid)
    end
    
    it "calculates age for travelers" do
      post quotes_path, params: valid_params
      
      quote = Quote.last
      expect(quote.travelers.count).to eq(1)
      expect(quote.travelers.first.age_at_quote).to eq(30)
    end
    
    it "creates nested associations" do
      post quotes_path, params: valid_params
      
      quote = Quote.last
      expect(quote.travelers.count).to eq(1)
      expect(quote.destinations.count).to eq(1)
      expect(quote.travelers.first.is_lead).to be true
    end
    
    it "renders new with invalid params" do
      invalid_params = valid_params.deep_dup
      invalid_params[:quote][:start_date] = 1.day.ago.to_date
      
      post quotes_path, params: invalid_params
      
      expect(response).to have_http_status(:unprocessable_entity)
      expect(session[:quote_uuid]).to be_nil
    end
  end
end
