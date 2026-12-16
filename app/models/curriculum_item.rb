class CurriculumItem < ApplicationRecord
  belongs_to :user
  belongs_to :curriculum_item_type
  belongs_to :journey_category, optional: true
  belongs_to :company, optional: true
  belongs_to :event, optional: true
  belongs_to :certificate, optional: true
  belongs_to :source_event_participant, class_name: "EventParticipant", optional: true

  include SafeAttachments

  has_one_attached :document
  validates_safe_attachments :document, max_size: 10.megabytes
  has_many :curriculum_item_members, dependent: :destroy

  accepts_nested_attributes_for :curriculum_item_members,
                                allow_destroy: true,
                                reject_if: ->(attributes) { attributes["user_id"].blank? && attributes["name"].blank? }

  enum :visibility, { private_record: 0, followers_only: 1, public_record: 2 }, prefix: true

  before_validation :assign_default_type, on: :create

  validates :title, presence: true
  validates :document_note, length: { maximum: 500 }, allow_blank: true
  validates :priority, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :source_event_participant_id, uniqueness: { scope: :user_id }, allow_nil: true
  validate :category_belongs_to_user
  validate :company_is_accessible
  validate :participant_belongs_to_user

  scope :prioritized, -> { order(priority: :desc, ended_on: :desc, updated_at: :desc) }

  def system_certificate?
    curriculum_item_type&.code == "system_certificate"
  end

  # Who sees the profile only gets the attached certificate when the owner chose to show it.
  def public_document?
    document_public? && document.attached?
  end

  # What the profile shows in place of a certificate the owner kept private.
  def hidden_document_note
    document_note.presence unless public_document?
  end

  def self.from_participant(participant, user:)
    certificate = participant.event.certificates.first
    new(
      user: user,
      source_event_participant: participant,
      event: participant.event,
      certificate: certificate,
      company: participant.event.company,
      title: participant.event.name,
      issuer: participant.event.company.name,
      description: participant.event.description,
      curriculum_item_type: CurriculumItemType.find_by!(code: certificate ? "system_certificate" : "event"),
      started_on: participant.event.start_date&.to_date,
      ended_on: participant.event.end_date&.to_date
    )
  end

  private

  def assign_default_type
    self.curriculum_item_type ||= CurriculumItemType.default_type
  end

  def category_belongs_to_user
    return if journey_category.blank? || journey_category.user_id == user_id

    errors.add(:journey_category, :invalid)
  end

  def company_is_accessible
    return if company.blank? || company.active?

    errors.add(:company, :invalid)
  end

  def participant_belongs_to_user
    return if source_event_participant.blank? || source_event_participant.user_id == user_id

    errors.add(:source_event_participant, :invalid)
  end
end
