class CompanyRelationshipsController < ApplicationController
  before_action :set_company
  before_action :set_relationship, only: %i[accept decline destroy]

  def index
    authorize! :list, CompanyRelationship.new(parent_company: @company)
    @relationships = CompanyRelationship
      .where(parent_company: @company).or(CompanyRelationship.where(child_company: @company))
      .includes(:parent_company, :child_company, :requester_company)
      .order(created_at: :desc)
  end

  def new
    @relationship = CompanyRelationship.new(requester_company: @company, parent_company: @company)
    authorize! :create, @relationship
  end

  def create
    target = Company.active.find(relationship_params[:target_company_id])
    parent, child = relationship_params[:direction] == "parent" ? [target, @company] : [@company, target]
    @relationship = CompanyRelationship.find_or_initialize_by(parent_company: parent, child_company: child)
    authorize! :create, @relationship

    if @relationship.accepted?
      @relationship.errors.add(:base, :already_exists)
    else
      @relationship.assign_attributes(requester_company: @company, status: :pending, responded_at: nil)
    end

    if @relationship.save
      redirect_to company_relationships_path, notice: t("app.company_relationships.request_sent")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def accept
    ensure_awaiting_company!
    @relationship.accept!
    redirect_to company_relationships_path, notice: t("app.company_relationships.accepted")
  end

  def decline
    ensure_awaiting_company!
    @relationship.decline!
    redirect_to company_relationships_path, notice: t("app.company_relationships.declined")
  end

  def destroy
    authorize! :destroy, @relationship
    @relationship.destroy!
    redirect_to company_relationships_path, notice: t("app.company_relationships.removed")
  end

  private

  def set_company
    require_selected_company!
  end

  def set_relationship
    @relationship = CompanyRelationship.find(params[:id])
    raise CanCan::AccessDenied unless [@relationship.parent_company_id, @relationship.child_company_id].include?(@company.id)
  end

  def ensure_awaiting_company!
    raise CanCan::AccessDenied unless @relationship.pending? && @relationship.awaiting_company == @company
    raise CanCan::AccessDenied unless current_user.admin? || current_user.master? || @company.created_by == current_user.id ||
      current_user.company_permission?(@company, "company_relationships", :edit)
  end

  def relationship_params
    params.require(:company_relationship).permit(:target_company_id, :direction)
  end
end
