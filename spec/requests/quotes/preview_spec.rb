require 'rails_helper'

RSpec.describe "Quote Preview", type: :request do
  let(:region) { create(:region, zone_number: 1, destination_multiplier: 1.0, cruise_amount: 50.0, snow_per_day_amount: 10.0) }
  let(:destination) { create(:destination, region: region) }
  
  let(:valid_preview_params) do
    {
      quote: {
        trip_type: Quote::SINGLE_RETURN,
        start_date: Date.tomorrow,
        end_date: Date.tomorrow + 7.days,
        cruise_selected: false,
        excess: 200,
        destination_ids: [destination.id],
        travelers_attributes: {
          '0' => {
            name: 'John Doe',
            date_of_birth: 30.years.ago.to_date
          }
        }
      }
    }
  end
  
  before do
    # Setup pricing data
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
  
  describe "POST /quotes/preview" do
    context "with valid minimum fields" do
      it "returns premium preview" do
        post preview_quotes_path, params: valid_preview_params
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('turbo-frame')
        expect(response.body).to include('Basic')
        expect(response.body).to include('Plus')
        expect(response.body).to include('Elite')
      end
      
      it "calculates premiums correctly" do
        post preview_quotes_path, params: valid_preview_params
        
        expect(response.body).to match(/\$\d+\.\d{2}/)
      end
      
      it "includes disclaimer text" do
        post preview_quotes_path, params: valid_preview_params
        
        expect(response.body).to include('These are estimates')
      end
      
      it "uses excess from params" do
        params = valid_preview_params.deep_dup
        params[:quote][:excess] = 300
        
        post preview_quotes_path, params: params
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('turbo-frame')
      end
    end
    
    context "with incomplete fields" do
      it "returns incomplete message when trip type missing" do
        post preview_quotes_path, params: { quote: { start_date: Date.tomorrow } }
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Complete the following')
        expect(response.body).to include('Select trip type')
      end
      
      it "returns incomplete message when dates missing" do
        post preview_quotes_path, params: { quote: { trip_type: Quote::SINGLE_RETURN } }
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Enter start date')
      end
      
      it "returns incomplete message when destinations missing" do
        params = valid_preview_params.deep_dup
        params[:quote][:destination_ids] = []
        
        post preview_quotes_path, params: params
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Select at least one destination')
      end
      
      it "returns incomplete message when travelers missing" do
        params = valid_preview_params.deep_dup
        params[:quote].delete(:travelers_attributes)
        
        post preview_quotes_path, params: params
        
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Add at least one traveler')
      end
    end
    
    context "with calculation errors" do
      it "returns error partial when calculation fails" do
        allow_any_instance_of(Premium).to receive(:to_money).and_raise(StandardError.new("Test error"))
        
        post preview_quotes_path, params: valid_preview_params
        
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include('Preview temporarily unavailable')
      end
    end
    
    context "does not save quote to database" do
      it "does not create a quote record" do
        expect {
          post preview_quotes_path, params: valid_preview_params
        }.not_to change(Quote, :count)
      end
    end
  end
end
