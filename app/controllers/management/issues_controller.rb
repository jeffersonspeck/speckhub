module Management
  class IssuesController < BaseController
    before_action :set_issue, only: %i[show edit update destroy]

    def index
      authorize! :read, Issue.new(company: @company, created_by: current_user)
      base_scope = @company.issues
      @metrics = {
        total: base_scope.count,
        active: base_scope.active.count,
        waiting: base_scope.where(status: %i[waiting_customer waiting_third_party]).count,
        overdue: base_scope.overdue.count
      }

      @issues = base_scope.includes(:vehicle, :responsible, :created_by)
      apply_filters
      @issues = @issues.order(updated_at: :desc).page(params[:page]).per(20)
      load_filters
    end

    def show
      authorize! :read, @issue
      @comment = @issue.issue_comments.build
      @comments = @issue.issue_comments.includes(:user, attachments_attachments: :blob).chronological
    end

    def new
      @issue = @company.issues.build(created_by: current_user)
      authorize! :create, @issue
      load_form_options
    end

    def create
      @issue = @company.issues.build(issue_params.merge(created_by: current_user))
      authorize! :create, @issue
      load_form_options

      if @issue.save
        redirect_to management_issue_path(@issue), notice: t("management.issues.flashes.created")
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize! :update, @issue
      load_form_options
    end

    def update
      authorize! :update, @issue
      load_form_options

      if @issue.update(issue_params)
        redirect_to management_issue_path(@issue), notice: t("management.issues.flashes.updated")
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      authorize! :destroy, @issue
      @issue.destroy!
      redirect_to management_issues_path, notice: t("management.issues.flashes.destroyed")
    end

    private

    def set_issue
      @issue = @company.issues.find(params[:id])
    end

    def apply_filters
      if params[:q].present?
        query = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
        @issues = @issues.where("issues.title ILIKE :query OR issues.description ILIKE :query", query: query)
      end
      @issues = @issues.where(status: params[:status]) if Issue.statuses.key?(params[:status])
      @issues = @issues.where(issue_type: params[:issue_type]) if Issue.issue_types.key?(params[:issue_type])
      @issues = @issues.where(priority: params[:priority]) if Issue.priorities.key?(params[:priority])
      @issues = @issues.where(vehicle_id: params[:vehicle_id]) if params[:vehicle_id].present?
      @issues = @issues.where(responsible_id: params[:responsible_id]) if params[:responsible_id].present?
    end

    def load_filters
      @vehicles = management_vehicles
      @people = management_people
    end

    def load_form_options
      @vehicles = management_vehicles
      @people = management_people
    end

    def issue_params
      params.require(:issue).permit(
        :title, :description, :issue_type, :vehicle_id, :responsible_id,
        :status, :priority, :due_on, attachments: []
      )
    end
  end
end
