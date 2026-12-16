json.extract! company, :id, :name, :email, :phone, :address, :city, :city_code, :zip_code, :province, :country, :website, :created_by, :created_at, :updated_at
json.url company_url(company, format: :json)
