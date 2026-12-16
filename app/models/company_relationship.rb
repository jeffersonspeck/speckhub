class CompanyRelationship < ApplicationRecord
  belongs_to :parent_company, class_name: "Company", inverse_of: :child_relationships
  belongs_to :child_company, class_name: "Company", inverse_of: :parent_relationships
  belongs_to :requester_company, class_name: "Company"

  enum :status, { pending: "pending", accepted: "accepted", declined: "declined" }, validate: true

  validates :child_company_id, uniqueness: { scope: :parent_company_id }
  validate :companies_are_different
  validate :requester_is_participant
  validate :accepted_relationship_does_not_create_cycle, if: :accepted?

  scope :accepted, -> { where(status: "accepted") }
  scope :pending, -> { where(status: "pending") }

  def other_company(company)
    company == parent_company ? child_company : parent_company
  end

  def awaiting_company
    requester_company == parent_company ? child_company : parent_company
  end

  def accept!
    update!(status: :accepted, responded_at: Time.current)
  end

  def decline!
    update!(status: :declined, responded_at: Time.current)
  end

  private

  def companies_are_different
    errors.add(:child_company, :same_company) if parent_company_id.present? && parent_company_id == child_company_id
  end

  def requester_is_participant
    return if requester_company_id.blank?
    return if [parent_company_id, child_company_id].include?(requester_company_id)

    errors.add(:requester_company, :not_participant)
  end

  def accepted_relationship_does_not_create_cycle
    return if parent_company_id.blank? || child_company_id.blank?

    queue = [child_company_id]
    visited = []
    until queue.empty?
      company_id = queue.shift
      next if visited.include?(company_id)
      if company_id == parent_company_id
        errors.add(:base, :cycle)
        return
      end

      visited << company_id
      queue.concat(self.class.accepted.where(parent_company_id: company_id).where.not(id: id).pluck(:child_company_id))
    end
  end
end
