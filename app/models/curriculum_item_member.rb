# A person who took part in a curriculum item, e.g. the student and the members of an examining board.
class CurriculumItemMember < ApplicationRecord
  ROLE_SUGGESTIONS = %w[student advisor co_advisor board_member board_chair substitute].freeze

  belongs_to :curriculum_item, touch: true
  belongs_to :user, optional: true
  belongs_to :company, optional: true

  before_validation :copy_registered_user_name

  validates :name, presence: true, length: { maximum: 160 }
  validates :role, length: { maximum: 120 }, allow_blank: true
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :company_is_active

  scope :ordered, -> { order(:position, :id) }

  private

  def copy_registered_user_name
    self.name = user.name if user
  end

  def company_is_active
    return if company.blank? || company.active? || !will_save_change_to_company_id?

    errors.add(:company, :invalid)
  end
end
