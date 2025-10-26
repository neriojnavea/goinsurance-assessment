# frozen_string_literal: true

class ValidationErrorsComponent < ViewComponent::Base
  def initialize(errors:)
    @errors = errors
  end

  def render?
    @errors.present? && @errors.any?
  end
end
