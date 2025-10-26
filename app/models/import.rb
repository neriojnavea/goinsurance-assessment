require "csv"

class Import
  def self.csv(file_path, model_class)
    unless File.exist?(file_path)
      return { success: false, message: "Error: File not found - #{file_path}" }
    end

    record_count = 0

    ActiveRecord::Base.transaction do
      model_class.delete_all
      CSV.foreach(file_path, headers: true, col_sep: ";") do |row|
        attributes = convert_decimals(row.to_h)
        attributes = attributes.reject { |k, _v| k.nil? || k.empty? || k == "created_at" || k == "updated_at" }
        model_class.create!(attributes)
        record_count += 1
      end
    end

    { success: true, message: "Imported #{record_count} records" }
  rescue ActiveRecord::RecordInvalid => e
    { success: false, message: "Error: Validation failed - #{e.message}" }
  rescue StandardError => e
    { success: false, message: "Error: #{e.message}" }
  end

  private

  def self.convert_decimals(attributes)
    attributes.transform_values do |value|
      if value.is_a?(String) && value.include?(",")
        value.tr(",", ".")
      else
        value
      end
    end
  end
end
