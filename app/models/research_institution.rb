class ResearchInstitution < ApplicationRecord
  belongs_to :contributable, polymorphic: true, touch: true
  belongs_to :company

  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :company_id, uniqueness: { scope: %i[contributable_type contributable_id] }
  validate :company_is_active

  scope :ordered, -> { order(:position, :id) }

  private

  def company_is_active
    return if company.blank? || company.active?

    errors.add(:company, :invalid)
  end
end
