module Management
  class PeopleController < BaseController
    def index
      authorize! :read, @company
      @people = management_people

      if params[:q].present?
        query = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
        @people = @people.where("users.name ILIKE :query OR users.email ILIKE :query OR users.document ILIKE :query", query: query)
      end

      @people = @people.page(params[:page]).per(18)
    end
  end
end
