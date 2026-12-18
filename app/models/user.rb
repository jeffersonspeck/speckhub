class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable,
         :lockable, :timeoutable, :trackable, :omniauthable

  attr_accessor :password_reset_in_progress

  before_create :generate_authentication_token
  before_create :set_default_role
  before_save :stamp_accepted_date

  mount_uploader :photo, UserPhotoUploader

  has_many :company_users
  has_many :event_participants
  has_many :accepted_company_users, -> { accepted }, class_name: "CompanyUser"
  has_many :companies, through: :accepted_company_users
  has_many :created_companies, class_name: "Company", foreign_key: "created_by", dependent: :nullify
  has_one :journey_profile, dependent: :destroy
  has_many :discussions, dependent: :destroy
  has_many :discussion_comments, dependent: :destroy
  has_many :content_reports, foreign_key: :reporter_id, dependent: :destroy
  has_many :reviewed_content_reports, class_name: "ContentReport", foreign_key: :reviewed_by_id, dependent: :nullify
  has_many :journey_categories, dependent: :destroy
  has_many :research_projects, dependent: :destroy
  has_many :curriculum_items, dependent: :destroy
  has_many :lattes_imports, dependent: :destroy
  has_many :curriculum_item_memberships, class_name: "CurriculumItemMember", dependent: :nullify
  has_many :research_portfolios, dependent: :destroy
  has_many :radar_items, -> { personal }, dependent: :destroy, inverse_of: :user
  has_many :registered_company_radar_items, -> { where.not(company_id: nil) }, class_name: "RadarItem", dependent: :nullify, inverse_of: :user
  has_many :radar_subscriptions, dependent: :destroy
  has_many :radar_pins, dependent: :destroy
  has_many :delphi_studies, dependent: :destroy
  has_many :delphi_participants, dependent: :nullify
  has_many :reading_circles, dependent: :destroy
  has_many :reading_circle_participants, dependent: :nullify
  has_many :research_contributions, class_name: "ResearchContributor", dependent: :nullify
  has_many :follows, foreign_key: :follower_id, dependent: :destroy
  has_many :followers, as: :followable, class_name: "Follow", dependent: :destroy
  has_many :navigation_favorites, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :authored_notifications, class_name: "Notification", foreign_key: :actor_id, inverse_of: :actor, dependent: :nullify
  has_many :sent_messages, class_name: "Message", foreign_key: :sender_id, inverse_of: :sender, dependent: :destroy
  has_many :received_messages, class_name: "Message", foreign_key: :recipient_id, inverse_of: :recipient, dependent: :destroy

  validates :role, presence: true
  validates :password, presence: true, confirmation: true, if: -> { password.present? }
  validates :password_confirmation, presence: true, if: -> { password.present? }
  validates :current_password, presence: true, on: :update, if: -> { password.present? && !password_reset_in_progress }
  validates :address, :phone, :city, :city_code, :zip_code, :province, :country, presence: true

  enum :role, { admin: 0, pay_user: 1, user: 2, global_viewer: 3, master: 4 }
  enum :document_type, { cpf: "CPF", cnpj: "CNPJ", passport: "Passport" }

  def self.roles_for(current_role)
    current_role == "admin" ? roles.keys : roles.keys - %w[admin global_viewer master]
  end

  scope :search, ->(query) {
    where("name ILIKE ? OR email ILIKE ? OR document ILIKE ?", "%#{query}%", "%#{query}%", "%#{query}%") if query.present?
  }

  def global_read_access?
    admin? || global_viewer? || master?
  end

  def accessible_companies
    return Company.all if global_read_access?

    linked_companies
  end

  def linked_companies
    Company
      .active
      .left_outer_joins(:company_users)
      .where(
        "companies.created_by = :user_id OR (company_users.user_id = :user_id AND company_users.status = :accepted)",
        user_id: id, accepted: "accepted"
      )
      .distinct
  end

  def linked_to_company?(company)
    company.present? && linked_companies.exists?(id: company.id)
  end

  def access_to_company?(company)
    company.present? && accessible_companies.exists?(id: company.id)
  end

  def company_permission?(company, routine, action)
    return false if company.blank?
    return true if global_read_access? || company.created_by == id

    accepted_company_users.find_by(company_id: company.id)&.company_role&.permission_allows?(routine, action) || false
  end

  # Always limited to the user's own institutions, even for roles that can read every company.
  def radar_company_ids
    @radar_company_ids ||= linked_companies.select { |company| company_permission?(company, "radar", :view) }.map(&:id)
  end

  def selected_company_id
    accessible_companies.pick(:id)
  end

  def public_journey_profile
    journey_profile if journey_profile&.public?
  end

  def anonymized_email
    User.anonymize_email(email)
  end

  def self.anonymize_email(address)
    return "" if address.blank?

    local, domain = address.to_s.split("@", 2)
    return mask_part(address) if domain.blank?

    domain_name, tld = domain.split(".", 2)
    "#{mask_part(local)}@#{mask_part(domain_name)}.#{tld}"
  end

  def self.mask_part(value)
    return "*" * value.to_s.length if value.to_s.length <= 2

    "#{value[0..1]}#{"*" * (value.length - 2)}"
  end
  private_class_method :mask_part

  def active_for_authentication?
    super && active?
  end

  def inactive_message
    active? ? super : :inactive
  end

  def after_confirmation
    ResearchContributors::LinkPendingByEmail.new(self).call
    link_delphi_participants!
    link_reading_circle_participants!
  end

  def reset_password(new_password, new_password_confirmation)
    self.password_reset_in_progress = true
    super
  end

  private

  def generate_authentication_token
    loop do
      self.authentication_token = Devise.friendly_token
      break unless User.exists?(authentication_token: authentication_token)
    end
  end

  def set_default_role
    self.role ||= :user
  end

  def stamp_accepted_date
    self.accepted_date = Time.current if accepted_terms? && (new_record? || accepted_terms_changed?)
  end

  def link_delphi_participants!
    DelphiParticipant.where(user_id: nil).where("LOWER(email) = ?", email.downcase).find_each do |participant|
      participant.update(user_id: id)
    end
  end

  def link_reading_circle_participants!
    ReadingCircleParticipant.where(user_id: nil).where("LOWER(email) = ?", email.downcase).find_each do |participant|
      participant.update(user_id: id)
    end
  end
end
