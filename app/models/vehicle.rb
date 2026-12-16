class Vehicle < ApplicationRecord
  belongs_to :company
  belongs_to :owner, class_name: "User", optional: true
  belongs_to :driver, class_name: "User", optional: true

  has_many :issues, dependent: :nullify
  has_many_attached :attachments

  enum :operational_status, {
    active: 0,
    maintenance: 1,
    inactive: 2,
    blocked: 3
  }, validate: true

  before_validation :normalize_identifiers

  validates :plate, :make, :model, :category, presence: true
  validates :plate, uniqueness: { scope: :company_id, case_sensitive: false }
  validates :renavam, uniqueness: { scope: :company_id }, allow_blank: true
  validates :chassis, uniqueness: { scope: :company_id, case_sensitive: false }, allow_blank: true
  validates :year, numericality: { only_integer: true, greater_than_or_equal_to: 1900, less_than_or_equal_to: ->(_) { Date.current.year + 1 } }, allow_blank: true
  validate :people_belong_to_company
  validate :acceptable_attachments

  scope :ordered, -> { order(:plate, :make, :model) }

  def display_name
    [plate, make, model].compact_blank.join(" - ")
  end

  private

  def normalize_identifiers
    self.plate = plate.to_s.gsub(/[^A-Za-z0-9]/, "").upcase.presence
    self.renavam = renavam.to_s.gsub(/\D/, "").presence
    self.chassis = chassis.to_s.gsub(/\s/, "").upcase.presence
  end

  def people_belong_to_company
    accepted_user_ids = company&.company_users&.accepted&.where(user_id: [owner_id, driver_id].compact)&.pluck(:user_id) || []
    errors.add(:owner, :invalid) if owner_id.present? && !accepted_user_ids.include?(owner_id)
    errors.add(:driver, :invalid) if driver_id.present? && !accepted_user_ids.include?(driver_id)
  end

  def acceptable_attachments
    attachments.each do |attachment|
      errors.add(:attachments, :too_large) if attachment.blob.byte_size > 15.megabytes
    end
  end
end
