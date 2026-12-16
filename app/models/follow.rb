class Follow < ApplicationRecord
  FOLLOWABLE_TYPES = %w[User Company].freeze

  belongs_to :follower, class_name: "User"
  belongs_to :followable, polymorphic: true

  validates :followable_type, inclusion: { in: FOLLOWABLE_TYPES }
  validates :followable_id, uniqueness: { scope: %i[follower_id followable_type] }
  validate :cannot_follow_self

  private

  def cannot_follow_self
    return unless followable_type == "User" && followable_id == follower_id

    errors.add(:followable, :invalid)
  end
end
