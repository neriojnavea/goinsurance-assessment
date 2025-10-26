# frozen_string_literal: true

class PremiumResultsComponent < ViewComponent::Base
  def initialize(quote:, basic_premium:, plus_premium:, elite_premium:, excess: 200)
    @quote = quote
    @basic_premium = basic_premium
    @plus_premium = plus_premium
    @elite_premium = elite_premium
    @excess = excess
  end
end
