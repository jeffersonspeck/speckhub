module Management
  class Vehicles
    def self.for_company(company)
      company.vehicles.includes(:owner, :driver).ordered
    end
  end
end
