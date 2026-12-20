class ResearchProject < ApplicationRecord
  belongs_to :user
  belongs_to :journey_category, optional: true
  belongs_to :research_portfolio, optional: true

  include SafeAttachments

  has_many_attached :files
  validates_safe_attachments :files, max_size: 25.megabytes
  has_many :research_contributors, as: :contributable, dependent: :destroy
  has_many :research_institutions, as: :contributable, dependent: :destroy
  has_many :companies, through: :research_institutions
  has_many :research_project_updates, dependent: :destroy
  has_many :delphi_studies, dependent: :destroy
  has_many :reading_circles, dependent: :destroy
  has_many :radar_item_links, dependent: :destroy
  has_many :radar_items, through: :radar_item_links

  accepts_nested_attributes_for :research_contributors,
                                allow_destroy: true,
                                reject_if: ->(attributes) { attributes["user_id"].blank? && attributes["name"].blank? }
  accepts_nested_attributes_for :research_institutions,
                                allow_destroy: true,
                                reject_if: ->(attributes) { attributes["company_id"].blank? }

  enum :status, { idea: 0, researching: 1, writing: 2, submitted: 3, approved: 4, published: 5, rejected: 6, archived: 7 }
  enum :visibility, { private_record: 0, followers_only: 1, public_record: 2 }, prefix: true

  validates :title, presence: true
  validates :priority, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :category_belongs_to_user
  validate :portfolio_belongs_to_user
  scope :prioritized, -> { order(priority: :desc, updated_at: :desc) }
  # What public pages (person and institution profiles) may show: public and already published.
  scope :publicly_listed, -> { visibility_public_record.published }
  scope :owned_or_contributed_by, ->(user) {
    contributed_ids = ResearchContributor.accepted.where(contributable_type: name, user_id: user.id).select(:contributable_id)
    where(user_id: user.id).or(where(id: contributed_ids))
  }
  scope :owned_by, ->(user) { where(user_id: user.id) }
  scope :contributed_by, ->(user) { owned_or_contributed_by(user).where.not(user_id: user.id) }
  # Read-only reach of the parent project (e.g. a co-advisor linked to the doctorate):
  # sees every research inside it, but only owners/contributors of the research itself may act on it.
  scope :in_portfolio_of, ->(user) { where(research_portfolio_id: ResearchPortfolio.owned_or_contributed_by(user).select(:id)) }
  # Everything inside the research (timeline, Delphi, reading circles) may be read by these people.
  scope :readable_by, ->(user) { owned_or_contributed_by(user).or(in_portfolio_of(user)) }
  scope :visible_to, ->(user) { readable_by(user).or(where(visibility: visibilities[:public_record])) }

  def notifiable_users(exclude: nil)
    people = []
    people << user if notify_by_email?
    people += research_contributors.accepted.where(notify_by_email: true).where.not(user_id: nil).includes(:user).filter_map(&:user)
    people.uniq.reject { |person| person == exclude }
  end

  private

  def category_belongs_to_user
    return if journey_category.blank? || journey_category.user_id == user_id

    errors.add(:journey_category, :invalid)
  end

  def portfolio_belongs_to_user
    return if research_portfolio.blank? || research_portfolio.user_id == user_id

    errors.add(:research_portfolio, :invalid)
  end
end
