class EventEvent < ApplicationRecord
  belongs_to :event
  belongs_to :sub_event, class_name: 'Event'
end
