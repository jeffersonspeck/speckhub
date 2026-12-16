module Management
  class VehiclesController < BaseController
    before_action :set_vehicle, only: %i[show edit update destroy]

    def index
      authorize! :read, Vehicle.new(company: @company)
      @vehicles = management_vehicles

      if params[:q].present?
        query = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
        @vehicles = @vehicles.where(
          "vehicles.plate ILIKE :query OR vehicles.renavam ILIKE :query OR vehicles.chassis ILIKE :query OR vehicles.make ILIKE :query OR vehicles.model ILIKE :query",
          query: query
        )
      end
      @vehicles = @vehicles.where(operational_status: params[:status]) if Vehicle.operational_statuses.key?(params[:status])
      @vehicles = @vehicles.page(params[:page]).per(18)
    end

    def show
      authorize! :read, @vehicle
    end

    def new
      @vehicle = @company.vehicles.build
      authorize! :create, @vehicle
      load_people
    end

    def create
      @vehicle = @company.vehicles.build(vehicle_params)
      authorize! :create, @vehicle
      load_people

      if @vehicle.save
        redirect_to management_vehicle_path(@vehicle), notice: t("management.vehicles.flashes.created")
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize! :update, @vehicle
      load_people
    end

    def update
      authorize! :update, @vehicle
      load_people

      if @vehicle.update(vehicle_params)
        redirect_to management_vehicle_path(@vehicle), notice: t("management.vehicles.flashes.updated")
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      authorize! :destroy, @vehicle
      @vehicle.destroy!
      redirect_to management_vehicles_path, notice: t("management.vehicles.flashes.destroyed")
    end

    private

    def set_vehicle
      @vehicle = @company.vehicles.find(params[:id])
    end

    def load_people
      @people = management_people
    end

    def vehicle_params
      params.require(:vehicle).permit(
        :plate, :renavam, :chassis, :make, :model, :year, :category,
        :operational_status, :owner_id, :driver_id, :notes, attachments: []
      )
    end
  end
end
