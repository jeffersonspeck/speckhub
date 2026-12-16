class CompanyRole < ApplicationRecord
  DEFAULT_NAMES = ["Professor", "Aluno", "Pesquisador", "Coordenador", "Colaborador"].freeze
  OWNER_NAME = "Administrador".freeze
  SYSTEM_NAME = "Sistema".freeze

  belongs_to :company
  has_many :company_users, dependent: :restrict_with_error
  has_many :company_role_permissions, dependent: :destroy

  after_create { CompanyRolePermission.ensure_defaults_for!(self) }

  scope :active, -> { where(active: true) }
  scope :requestable, -> { where(requestable: true) }
  scope :ordered, -> { order(:position, :name) }

  validates :name, presence: true, length: { maximum: 80 }, uniqueness: { scope: :company_id, case_sensitive: false }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  def permission_allows?(routine, action)
    company_role_permissions.find_by(routine: routine.to_s)&.allows?(action) || false
  end

  def self.create_defaults_for!(company)
    DEFAULT_NAMES.each_with_index do |name, position|
      company.company_roles.find_or_create_by!(name: name) do |role|
        role.position = position
      end
    end
  end

  def self.create_owner_role_for!(company)
    company.company_roles.find_or_create_by!(name: OWNER_NAME) do |role|
      role.position = company.company_roles.maximum(:position).to_i + 1
      role.requestable = false
    end.tap do |role|
      role.update!(requestable: false) if role.requestable?
    end
  end

  def self.create_system_role_for!(company)
    company.company_roles.find_or_create_by!(name: SYSTEM_NAME) do |role|
      role.position = company.company_roles.maximum(:position).to_i + 1
      role.requestable = false
      role.system_role = true
    end
  end
end
