class CompanyRolePermissionsController < ApplicationController
  before_action :set_company
  before_action :ensure_company_owner!
  before_action :set_company_role

  def edit
    CompanyRolePermission.ensure_defaults_for!(@company_role)
    @permissions = @company_role.company_role_permissions.ordered
  end

  def update
    CompanyRolePermission.ensure_defaults_for!(@company_role)
    permitted = permission_params

    CompanyRolePermission.transaction do
      @company_role.company_role_permissions.each do |permission|
        attrs = permitted[permission.routine] || {}
        permission.update!(
          can_view: attrs[:can_view] == "1",
          can_list: attrs[:can_list] == "1",
          can_edit: attrs[:can_edit] == "1",
          can_delete: attrs[:can_delete] == "1"
        )
      end
    end

    redirect_to company_roles_path, notice: t("app.company_role_permissions.updated")
  end

  private

  def set_company
    require_selected_company!
  end

  # Deliberately not routed through the company_role_permissions matrix itself:
  # a role granted "company_roles: edit" manages roles, but must not be able to
  # grant itself broader access by editing the permission matrix.
  def ensure_company_owner!
    raise CanCan::AccessDenied unless current_user.admin? || current_user.master? || @company.created_by == current_user.id
  end

  def set_company_role
    @company_role = @company.company_roles.find(params[:company_role_id])
  end

  def permission_params
    params.require(:permissions).permit(
      CompanyRolePermission::ROUTINES.keys.index_with { %i[can_view can_list can_edit can_delete] }
    )
  end
end
