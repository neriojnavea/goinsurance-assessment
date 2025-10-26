require 'rails_helper'

RSpec.describe QuoteDestination, type: :model do
  describe 'associations' do
    it { should belong_to(:quote) }
    it { should belong_to(:destination).class_name('Pricing::Destination') }
  end

  describe 'uniqueness constraint' do
    it 'prevents duplicate quote-destination pairs' do
      quote = create(:quote)
      destination = create(:destination)
      create(:quote_destination, quote: quote, destination: destination)

      duplicate = build(:quote_destination, quote: quote, destination: destination)
      expect { duplicate.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end
end
