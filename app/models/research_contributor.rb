class ResearchContributor < ApplicationRecord
  belongs_to :contributable, polymorphic: true, touch: true
  belongs_to :user, optional: true
  belongs_to :company, optional: true
  belongs_to :contributor_role

  enum :status, { pending: 0, accepted: 1, declined: 2 }, validate: true

  before_validation :copy_registered_user_details
  before_validation :assign_default_contributor_role, on: :create
  before_validation :assign_initial_status, on: :create
  after_create_commit :notify_contributor_added

  validates :name, presence: true, length: { maximum: 160 }
  validates :email, length: { maximum: 255 }, allow_blank: true
  validates :affiliation, :orcid, length: { maximum: 160 }, allow_blank: true
  validates :user_id, uniqueness: { scope: %i[contributable_type contributable_id] }, allow_nil: true

  scope :ordered, -> { order(:position, :name, :id) }

  def registered?
    user_id.present?
  end

  def contributable_title
    contributable.respond_to?(:title) ? contributable.title : contributable&.name
  end

  def accept!
    update!(status: :accepted)
  end

  def decline!
    update!(status: :declined)
  end

  # Those who still have something to do: create an account or answer the invitation.
  def alertable?
    email.present? && !owner_link? && (pending? || !registered?) && !declined?
  end

  def resend_alert
    link_registered_user unless registered?
    deliver_alert
  end

  private

  # Whoever signed up before being added by email only has the invitation left to answer.
  def link_registered_user
    account = User.where.not(confirmed_at: nil).find_by("LOWER(email) = ?", email.strip.downcase)
    return if account.nil? || update(user: account, status: :pending)

    restore_attributes
  end

  def copy_registered_user_details
    return unless user

    self.name = user.name
    self.email = user.email if email.blank?
  end

  def assign_initial_status
    self.status = !owner_link? && user_id.present? ? "pending" : "accepted"
  end

  def assign_default_contributor_role
    self.contributor_role ||= ContributorRole.fallback_role
  end

  # The person adding contributors (the research/project owner) linking themselves
  # as a contributor -- no invitation is needed since they already have full access.
  def owner_link?
    owner = contributable&.user
    return false unless owner

    return true if user_id.present? && user_id == owner.id

    email.present? && owner.email.present? && email.strip.casecmp?(owner.email.strip)
  end

  def notify_contributor_added
    deliver_alert unless email.blank? || owner_link?
  end

  def deliver_alert
    if pending?
      ResearchContributorMailer.invitation_pending(self).deliver_now
    else
      ResearchContributorMailer.added_notification(self).deliver_now
    end
    true
  rescue StandardError => e
    Rails.logger.error("ResearchContributor##{id} deliver_alert failed: #{e.message}")
    false
  end
end
