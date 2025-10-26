# frozen_string_literal: true

class PremiumBreakdownComponent < ViewComponent::Base
  def initialize(premium:)
    @premium = premium
    @breakdown = premium.breakdown
  end

  def parent_text_color
    @premium.level_of_cover == "elite" ? "text-white" : "text-gray-700"
  end

  def border_color
    @premium.level_of_cover == "elite" ? "border-white/20" : "border-gray-200"
  end
end
