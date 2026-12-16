class CompanyRolePermission < ApplicationRecord
  # Defaults mirror each routine's current (pre-feature) effective access, so a
  # freshly created role behaves exactly like today until an owner edits it.
  ROUTINES = {
    "company_settings" => { can_view: false, can_list: false, can_edit: false, can_delete: false },
    "company_roles" => { can_view: false, can_list: false, can_edit: false, can_delete: false },
    "company_users" => { can_view: false, can_list: false, can_edit: false, can_delete: false },
    "company_relationships" => { can_view: false, can_list: false, can_edit: false, can_delete: false },
    "events" => { can_view: true, can_list: true, can_edit: false, can_delete: false },
    "event_participants" => { can_view: false, can_list: false, can_edit: false, can_delete: false },
    "certificates" => { can_view: true, can_list: true, can_edit: false, can_delete: false },
    "certificate_templates" => { can_view: true, can_list: true, can_edit: true, can_delete: true },
    "links" => { can_view: true, can_list: true, can_edit: true, can_delete: true },
    "radar" => { can_view: true, can_list: true, can_edit: false, can_delete: false }
  }.freeze

  belongs_to :company_role

  validates :routine, presence: true, inclusion: { in: ROUTINES.keys }, uniqueness: { scope: :company_role_id }

  scope :ordered, -> { order(:routine) }

  NO_CRUD = { can_view: false, can_list: false, can_edit: false, can_delete: false }.freeze

  def self.ensure_defaults_for!(company_role)
    owner = company_role.name == CompanyRole::OWNER_NAME

    ROUTINES.each do |routine, defaults|
      next if company_role.company_role_permissions.exists?(routine: routine)

      attrs = if owner
        { can_view: true, can_list: true, can_edit: true, can_delete: true }
      elsif company_role.system_role?
        NO_CRUD
      else
        defaults
      end
      company_role.company_role_permissions.create!(routine: routine, **attrs)
    end
  end

  def allows?(action)
    case action.to_sym
    when :view then can_view?
    when :list then can_list?
    when :edit then can_edit?
    when :delete then can_delete?
    end
  end

  def localized_routine
    I18n.t("app.company_role_permissions.routines.#{routine}")
  end
end
