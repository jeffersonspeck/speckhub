# An event or journal a researcher or an institution is keeping an eye on. It may be linked
# to any number of research projects, or to none.
class RadarItem < ApplicationRecord
  include RadarCalls
  include RadarIdentity
  include RadarSharing

  URL_FIELDS = %i[url submission_url template_url].freeze
  DATE_FIELDS = %i[submission_on notification_on camera_ready_on starts_on ends_on].freeze
  IMAGE_TYPES = %w[image/png image/jpeg image/webp image/gif].freeze
  IMAGE_MAX_SIZE = 5.megabytes

  Milestone = Struct.new(:field, :date, :days)

  # For an item of an institution, the user is only who registered it.
  belongs_to :user, optional: true
  belongs_to :company, optional: true
  has_many :radar_item_links, dependent: :destroy
  has_many :research_projects, through: :radar_item_links
  has_many :radar_subscriptions, dependent: :destroy

  has_one_attached :image
  include SafeAttachments

  has_many_attached :templates
  validates_safe_attachments :templates, max_size: 25.megabytes

  enum :kind, { event: 0, journal: 1 }, prefix: true, validate: true

  # Only events take place over a period; a journal uses starts_on as its publication date.
  before_validation { self.ends_on = nil if kind_journal? }

  normalizes :name, :acronym, :impact, *URL_FIELDS, with: ->(value) { value.strip.presence }

  validates :name, presence: true, length: { maximum: 160 }
  validates :user, presence: true, unless: :company
  validates :acronym, length: { maximum: 40 }
  validates :year, numericality: { only_integer: true, in: 1900..2100 }, allow_nil: true
  validates :impact, length: { maximum: 80 }
  validate :urls_are_http
  validate :end_is_not_before_start
  validate :image_is_acceptable

  scope :personal, -> { where(company_id: nil) }
  # Items kept by institutions the user belongs to and whose radar their role may see.
  scope :of_institutions_for, ->(user, companies: nil) {
    ids = user.radar_company_ids
    ids &= companies.map(&:id) if companies
    where(company_id: ids)
  }
  scope :pickable_by, ->(user) { personal.where(user_id: user.id).or(of_institutions_for(user)) }
  scope :on_radar_of, ->(user) {
    personal.where(user_id: user.id).or(of_institutions_for(user).where(id: RadarSubscription.where(user_id: user.id).select(:radar_item_id)))
  }
  scope :visible_to, ->(user) {
    shared_ids = RadarItemLink.where(research_project_id: ResearchProject.owned_or_contributed_by(user).select(:id)).select(:radar_item_id)
    pickable_by(user).or(where(id: shared_ids))
  }
  scope :for_listing, -> { with_attached_image.includes(:company, parent: { image_attachment: :blob }) }
  scope :without_research, -> { where.missing(:radar_item_links) }

  # Institution items worth offering: not over yet, and not the same event or journal as
  # something already on the user's radar (or among the given items).
  def self.suggestions_for(user, companies: nil, except: [])
    known_keys = on_radar_of(user).pluck(:identity_key) + except.map(&:identity_key)
    of_institutions_for(user, companies: companies).where.not(identity_key: known_keys)
      .for_listing.reject(&:finished?).uniq(&:identity_key).sort_by { |item| item.full_name.downcase }
  end

  # Every date of the item, oldest first; days is negative once a date has passed. The days
  # of an event count as a single date, which is :ongoing while it takes place.
  def schedule(today = Date.current)
    from, to = takes_place
    ongoing = from && to && from < today && to >= today
    held = ongoing ? { ongoing: to } : { starts_on: from, ends_on: (to unless from) }
    held.merge(submission_on: submission_on, notification_on: notification_on, camera_ready_on: camera_ready_on).compact
      .map { |field, date| Milestone.new(field, date, field == :ongoing ? 0 : (date - today).to_i) }
      .sort_by.with_index { |milestone, index| [ milestone.date, index ] }
  end

  def upcoming_dates(today = Date.current)
    schedule(today).reject { |milestone| milestone.days.negative? }.sort_by.with_index { |milestone, index| [ milestone.days, index ] }
  end

  # The next date takes over once the previous one passes; nil when nothing is left ahead.
  def next_milestone(today = Date.current)
    upcoming_dates(today).first
  end

  def dated?
    [submission_on, notification_on, camera_ready_on, *takes_place].any?
  end

  def finished?
    dated? && next_milestone.nil?
  end

  private

  def urls_are_http
    URL_FIELDS.each do |field|
      next if self[field].blank?

      uri = URI.parse(self[field])
      errors.add(field, :invalid) unless uri.is_a?(URI::HTTP) && uri.host.present?
    rescue URI::InvalidURIError
      errors.add(field, :invalid)
    end
  end

  def end_is_not_before_start
    errors.add(:ends_on, :before_start) if starts_on && ends_on && ends_on < starts_on
  end

  def image_is_acceptable
    return unless image.attached?

    errors.add(:image, :unsupported_image) unless image.content_type.in?(IMAGE_TYPES)
    errors.add(:image, :image_too_large) if image.blob.byte_size > IMAGE_MAX_SIZE
  end
end
