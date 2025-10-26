require "rails_helper"

RSpec.describe TravelerFieldsComponent, type: :component do
  include ViewComponent::TestHelpers
  include Capybara::RSpecMatchers
  
  let(:page) { Capybara::Node::Simple.new(rendered_content) }
  
  let(:quote) { build(:quote) }
  let(:traveler) { build(:traveler) }
  let(:form_builder) do
    ActionView::Helpers::FormBuilder.new(
      :quote,
      quote,
      vc_test_controller.view_context,
      {}
    )
  end
  let(:traveler_form_builder) do
    ActionView::Helpers::FormBuilder.new(
      "quote[travelers_attributes][#{index}]",
      traveler,
      vc_test_controller.view_context,
      {}
    )
  end
  
  def render_component(traveler, index, is_lead)
    render_inline(described_class.new(
      form: traveler_form_builder,
      traveler: traveler,
      index: index,
      is_lead: is_lead
    ))
  end
  
  context "lead traveler" do
    let(:index) { 0 }
    let(:is_lead) { true }
    
    before { render_component(traveler, index, is_lead) }

    it "renders all 4 fields" do
      expect(page).to have_field('quote[travelers_attributes][0][name]')
      expect(page).to have_field('quote[travelers_attributes][0][date_of_birth]')
      expect(page).to have_field('quote[travelers_attributes][0][email]')
      expect(page).to have_field('quote[travelers_attributes][0][mobile]')
    end

    it "displays lead traveler heading" do
      expect(page).to have_text("Lead Traveler")
    end

    it "has visual distinction with blue background" do
      expect(page).to have_css('.bg-blue-50')
      expect(page).to have_css('.border-blue-200')
    end

    it "does not render remove button" do
      expect(page).not_to have_button("Remove Traveler")
    end

    it "includes hidden is_lead field set to true" do
      expect(page).to have_field('quote[travelers_attributes][0][is_lead]', type: 'hidden', with: 'true')
    end
  end

  context "additional traveler" do
    let(:index) { 1 }
    let(:is_lead) { false }
    
    before { render_component(traveler, index, is_lead) }

    it "renders all 4 fields" do
      expect(page).to have_field('quote[travelers_attributes][1][name]')
      expect(page).to have_field('quote[travelers_attributes][1][date_of_birth]')
      expect(page).to have_field('quote[travelers_attributes][1][email]')
      expect(page).to have_field('quote[travelers_attributes][1][mobile]')
    end

    it "displays traveler number heading" do
      expect(page).to have_text("Traveler 2")
    end

    it "has gray background" do
      expect(page).to have_css('.bg-gray-50')
      expect(page).to have_css('.border-gray-200')
    end

    it "renders remove button" do
      expect(page).to have_button("Remove Traveler")
      expect(page).to have_css('[data-action="click->traveler#remove"]')
    end

    it "includes hidden is_lead field set to false" do
      expect(page).to have_field('quote[travelers_attributes][1][is_lead]', type: 'hidden', with: 'false')
    end
  end
end
