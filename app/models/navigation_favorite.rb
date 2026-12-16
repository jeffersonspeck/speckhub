class NavigationFavorite < ApplicationRecord
  belongs_to :user

  validates :key, presence: true, uniqueness: { scope: :user_id }, inclusion: { in: NavigationItem.keys }
end
