class ResearchPortfolio < ApplicationRecord
  belongs_to :user
  belongs_to :research_project_type
  has_many :research_projects, dependent: :nullify
  has_many :research_contributors, as: :contributable, dependent: :destroy
  has_many :research_institutions, as: :contributable, dependent: :destroy

  accepts_nested_attributes_for :research_contributors,
                                allow_destroy: true,
                                reject_if: ->(attributes) { attributes["user_id"].blank? && attributes["name"].blank? }
  accepts_nested_attributes_for :research_institutions,
                                allow_destroy: true,
                                reject_if: ->(attributes) { attributes["company_id"].blank? }

  before_validation :assign_default_project_type, on: :create

  enum :status, { planning: 0, active: 1, completed: 2, archived: 3 }, validate: true

  validates :name, presence: true, length: { maximum: 160 }, uniqueness: { scope: :user_id, case_sensitive: false }
  validate :end_date_is_not_before_start_date
  validate :research_project_type_is_available

  scope :recent_first, -> { order(updated_at: :desc) }
  scope :owned_or_contributed_by, ->(user) {
    contributed_ids = ResearchContributor.accepted.where(contributable_type: name, user_id: user.id).select(:contributable_id)
    where(user_id: user.id).or(where(id: contributed_ids))
  }

  private

  def assign_default_project_type
    self.research_project_type ||= ResearchProjectType.default_type
  end

  def end_date_is_not_before_start_date
    return if started_on.blank? || ended_on.blank? || ended_on >= started_on

    errors.add(:ended_on, :before_start)
  end

  def research_project_type_is_available
    return if research_project_type.blank? || research_project_type.active?
    return if persisted? && !will_save_change_to_research_project_type_id?

    errors.add(:research_project_type, :inactive)
  end
end
