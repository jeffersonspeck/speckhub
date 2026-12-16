class Company < ApplicationRecord
  include Sluggable

  belongs_to :creator, class_name: "User", foreign_key: "created_by", optional: true
  has_many :company_users, dependent: :destroy
  has_many :accepted_company_users, -> { accepted }, class_name: "CompanyUser"
  has_many :company_roles, -> { ordered }, dependent: :destroy
  has_many :events
  has_many :certificate_templates
  has_many :links
  has_many :radar_items, dependent: :destroy
  has_many :radar_pins, dependent: :destroy
  has_many :users, through: :accepted_company_users
  has_many :parent_relationships, class_name: "CompanyRelationship", foreign_key: :child_company_id, inverse_of: :child_company, dependent: :destroy
  has_many :child_relationships, class_name: "CompanyRelationship", foreign_key: :parent_company_id, inverse_of: :parent_company, dependent: :destroy
  has_many :parent_companies, through: :parent_relationships, source: :parent_company
  has_many :child_companies, through: :child_relationships, source: :child_company
  has_many :research_institutions, dependent: :destroy
  has_many :research_projects, through: :research_institutions, source: :contributable, source_type: "ResearchProject"
  has_many :curriculum_items, dependent: :nullify
  has_many :curriculum_item_members, dependent: :nullify
  has_many :followers, as: :followable, class_name: "Follow", dependent: :destroy

  scope :active, -> { where(active: true) }

  validates :document, uniqueness: { scope: [:document_type], message: :document_taken }, allow_blank: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, message: "email inválido" }, allow_blank: true

  enum :document_type, { cpf: "CPF", cnpj: "CNPJ", other: "Outros" }

  mount_uploader :logo, CompanyLogoUploader
  validate :logo_size_validation

  validates :name, presence: true
  validates :email, :document, :phone, :address, :city, :city_code, :zip_code, :province, :country, presence: true, if: :created_by?

  after_create :create_default_roles_and_owner_membership
  def formatted_name
    "Instituição: #{name}"
  end

  def transfer_ownership!(new_owner)
    raise ArgumentError, "new owner must be an accepted member" unless accepted_company_users.exists?(user_id: new_owner.id)

    owner_role = CompanyRole.create_owner_role_for!(self)
    transaction do
      company_users.find_by!(user: new_owner).update!(company_role: owner_role, status: :accepted, responded_at: Time.current)
      update!(created_by: new_owner.id)
    end
  end

  def logo_size_validation
    if logo.file && logo.file.size > 5.megabytes
      errors.add(:logo, "deve ter menos de 5MB")
    end
  end

  private

  def create_default_roles_and_owner_membership
    CompanyRole.create_defaults_for!(self)
    CompanyRole.create_system_role_for!(self)
    owner_role = CompanyRole.create_owner_role_for!(self)
    return if creator.nil?

    company_users.create!(
      user: creator,
      company_role: owner_role,
      status: :accepted,
      initiated_by: :institution,
      requested_by: creator,
      responded_at: Time.current
    )
  end

  def slug_source
    name.presence || "instituicao"
  end
end
