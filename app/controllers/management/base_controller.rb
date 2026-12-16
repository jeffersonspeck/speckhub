module Management
  class BaseController < ApplicationController
    before_action :set_management_company

    private

    def set_management_company
      require_selected_company!
    end

    def management_people
      @management_people ||= Management::People.for_company(@company)
    end

    def management_vehicles
      @management_vehicles ||= Management::Vehicles.for_company(@company)
    end
  end
end
