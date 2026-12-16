class JourneyCategory < ApplicationRecord
  belongs_to :user
  has_many :research_projects, dependent: :nullify
  has_many :curriculum_items, dependent: :nullify

  validates :name, presence: true, uniqueness: { scope: :user_id, case_sensitive: false }
  validates :color, format: { with: /\A#[0-9a-f]{6}\z/i }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  default_scope { order(:position, :name) }
end
