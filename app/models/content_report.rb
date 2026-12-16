class ContentReport < ApplicationRecord
  ALLOWED_REPORTABLE_TYPES = %w[
    User JourneyProfile Company Event ResearchProject CurriculumItem Discussion DiscussionComment
  ].freeze
  REASONS = %w[spam harassment hate misinformation inappropriate copyright privacy other].freeze

  belongs_to :reporter, class_name: "User"
  belongs_to :reportable, polymorphic: true
  belongs_to :reviewed_by, class_name: "User", optional: true

  enum :status, { pending: 0, reviewing: 1, actioned: 2, dismissed: 3 }, validate: true

  validates :reason, presence: true, inclusion: { in: REASONS }
  validates :reportable_type, inclusion: { in: ALLOWED_REPORTABLE_TYPES }
  validates :details, length: { maximum: 5_000 }
  validates :reported_url, length: { maximum: 2_000 }

  scope :recent, -> { order(created_at: :desc) }

  before_validation :capture_snapshot, on: :create

  def mark_reviewed_by!(reviewer, attributes)
    assign_attributes(attributes.slice(:status, :resolution_notes))
    self.reviewed_by = reviewer
    self.reviewed_at = Time.current
    save!
  end

  def reportable_label
    case reportable
    when User then reportable.name
    when JourneyProfile then reportable.user.name
    when Company, Event then reportable.name
    when Discussion then reportable.title
    when ResearchProject, CurriculumItem then reportable.title
    when DiscussionComment then reportable.body.truncate(90)
    else reportable.to_s
    end
  end

  private

  def capture_snapshot
    self.content_snapshot ||= case reportable
    when Discussion then [reportable.title, reportable.body].join("\n\n")
    when DiscussionComment then reportable.body
    when ResearchProject then [reportable.title, reportable.summary].compact.join("\n\n")
    when CurriculumItem then [reportable.title, reportable.description].compact.join("\n\n")
    when JourneyProfile then [reportable.user.name, reportable.headline, reportable.bio].compact.join("\n\n")
    when Event then [reportable.name, reportable.description].compact.join("\n\n")
    when Company then reportable.name
    when User then reportable.name
    end
  end
end
