json.extract! event_participant, :id, :event_id, :name, :document, :document_type, :phone, :email, :created_at, :updated_at
json.url event_participant_url(event_participant, format: :json)
