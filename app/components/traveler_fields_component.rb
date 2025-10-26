# frozen_string_literal: true

class TravelerFieldsComponent < ViewComponent::Base
  def initialize(form:, traveler:, index:, is_lead:)
    @form = form
    @traveler = traveler
    @index = index
    @is_lead = is_lead
  end

  def container_classes
    base_classes = "p-4 rounded-md mb-4"
    @is_lead ? "#{base_classes} bg-blue-50 border-2 border-blue-200" : "#{base_classes} bg-gray-50 border border-gray-200"
  end

  def heading_text
    @is_lead ? "Lead Traveler" : "Traveler #{@index + 1}"
  end
end
