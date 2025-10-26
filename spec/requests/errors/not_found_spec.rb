require 'rails_helper'

RSpec.describe 'Error Handling - 404 Not Found', type: :request do
  describe 'GET /quotes/:uuid' do
    context 'with invalid UUID format' do
      it 'redirects to new quote path (access denied)' do
        get quote_path('INVALID-UUID')
        expect(response).to redirect_to(new_quote_path)
      end

      it 'displays access denied message' do
        get quote_path('INVALID-UUID')
        expect(flash[:alert]).to eq('Quote not found or access denied')
      end
    end

    context 'with non-existent quote UUID' do
      it 'redirects to new quote path (access denied)' do
        get quote_path('QT-ABCDEF')
        expect(response).to redirect_to(new_quote_path)
      end
    end
  end
end
