# Puts an institution's radar item on a researcher's own radar. It is a reference, not a
# copy, so the researcher always sees the dates the institution maintains.
class RadarSubscription < ApplicationRecord
  belongs_to :user
  belongs_to :radar_item

  validates :radar_item_id, uniqueness: { scope: :user_id }
end
