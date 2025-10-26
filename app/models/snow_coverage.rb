class SnowCoverage < ApplicationRecord
  belongs_to :quote

  validates :start_date, presence: true
  validates :end_date, presence: true
  validate :end_date_after_start_date

  def days
    return nil unless start_date && end_date

    (end_date - start_date).to_i + 1
  end

  private

  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?

    errors.add(:end_date, "must be on or after start date") if end_date < start_date
  end
end
