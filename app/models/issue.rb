class Issue < ApplicationRecord
  belongs_to :company
  belongs_to :vehicle, optional: true
  belongs_to :responsible, class_name: "User", optional: true
  belongs_to :created_by, class_name: "User"

  has_many :issue_comments, dependent: :destroy
  has_many_attached :attachments

  enum :issue_type, {
    document: 0,
    license: 1,
    contract: 2,
    service: 3,
    financial: 4,
    third_party: 5,
    support: 6
  }, prefix: true, validate: true

  enum :status, {
    open: 0,
    analyzing: 1,
    waiting_customer: 2,
    waiting_third_party: 3,
    completed: 4,
    canceled: 5
  }, validate: true

  enum :priority, {
    low: 0,
    normal: 1,
    high: 2,
    critical: 3
  }, prefix: true, validate: true

  validates :title, presence: true, length: { maximum: 180 }
  validates :description, presence: true, length: { maximum: 20_000 }
  validate :vehicle_belongs_to_company
  validate :responsible_belongs_to_company
  validate :acceptable_attachments

  scope :active, -> { where.not(status: %i[completed canceled]) }
  scope :overdue, -> { active.where(due_on: ...Date.current) }
  scope :recent, -> { order(updated_at: :desc) }

  def overdue?
    due_on.present? && due_on < Date.current && !completed? && !canceled?
  end

  private

  def vehicle_belongs_to_company
    return if vehicle.blank? || vehicle.company_id == company_id

    errors.add(:vehicle, :invalid)
  end

  def responsible_belongs_to_company
    return if responsible_id.blank? || company&.company_users&.accepted&.exists?(user_id: responsible_id)

    errors.add(:responsible, :invalid)
  end

  def acceptable_attachments
    attachments.each do |attachment|
      errors.add(:attachments, :too_large) if attachment.blob.byte_size > 15.megabytes
    end
  end
end
