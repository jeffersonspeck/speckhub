class CompanyUser < ApplicationRecord
  belongs_to :user
  belongs_to :company
  belongs_to :company_role
  belongs_to :requested_by, class_name: "User", optional: true

  enum :status, { pending: "pending", accepted: "accepted", declined: "declined" }, validate: true
  enum :initiated_by, { user: "user", institution: "institution" }, prefix: true, validate: true

  validates :user_id, uniqueness: { scope: :company_id, message: :already_linked }
  validate :role_belongs_to_company

  scope :accepted, -> { where(status: "accepted") }
  scope :pending, -> { where(status: "pending") }

  delegate :name, to: :company_role, prefix: true

  def role
    company_role_name
  end

  def awaiting_institution?
    pending? && initiated_by_user?
  end

  def awaiting_user?
    pending? && initiated_by_institution?
  end

  def accept!
    update!(status: :accepted, responded_at: Time.current)
  end

  def decline!
    update!(status: :declined, responded_at: Time.current)
  end

  def request_ownership!
    raise ArgumentError, "company already has an owner" if company.created_by.present?
    raise ArgumentError, "membership was declined" if declined?

    update!(requests_ownership: true)
  end

  def approve_ownership!
    raise ArgumentError, "company already has an owner" if company.created_by.present?

    owner_role = CompanyRole.create_owner_role_for!(company)
    transaction do
      update!(company_role: owner_role, status: :accepted, requests_ownership: false, responded_at: Time.current)
      company.update_column(:created_by, user_id)
    end
  end

  def reject_ownership!
    update!(requests_ownership: false)
  end

  private

  def role_belongs_to_company
    return if company_role.blank? || company.blank? || company_role.company_id == company_id

    errors.add(:company_role, :wrong_company)
  end
end
