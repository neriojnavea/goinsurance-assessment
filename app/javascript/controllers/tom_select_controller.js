import { Controller } from "@hotwired/stimulus"
import TomSelect from "tom-select"

export default class extends Controller {
  connect() {
    this.select = new TomSelect(this.element, {
      plugins: ['remove_button', 'clear_button'],
      placeholder: 'Search and select destinations...',
      maxItems: null,
      closeAfterSelect: false,
      hidePlaceholder: false,
      onItemAdd: function() {
        this.setTextboxValue('');
        this.refreshOptions();
      },
      render: {
        no_results: function(data, escape) {
          return '<div class="no-results">No destinations found matching "' + escape(data.input) + '"</div>';
        }
      }
    })
  }

  disconnect() {
    if (this.select) {
      this.select.destroy()
    }
  }
}
