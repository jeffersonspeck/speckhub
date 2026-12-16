json.extract! event, :id, :company_id, :name, :description, :start_date, :end_date, :venue_name, :zip_code, :address, :address_number, :address_obs, :neighborhood, :city, :city_code, :province, :country, :contact_email, :contact_phone, :is_online, :online_link, :created_by, :created_at, :updated_at
json.url event_url(event, format: :json)
