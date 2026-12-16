class DelphiParticipant < ApplicationRecord
  belongs_to :delphi_study
  belongs_to :user, optional: true
  belongs_to :last_finalized_round, class_name: "DelphiRound", optional: true
  belongs_to :last_accessed_round, class_name: "DelphiRound", optional: true
  belongs_to :delphi_participant_group, optional: true

  has_many :delphi_responses, dependent: :destroy

  enum :status, { invited: 0, active: 1, declined: 2, removed: 3 }

  before_validation :copy_registered_user_details
  before_validation :generate_token, on: :create
  before_validation :assign_invited_at, on: :create
  after_create_commit :notify_invited

  validates :name, presence: true, length: { maximum: 160 }
  validates :email, presence: true, length: { maximum: 255 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :token, presence: true, uniqueness: true
  validates :user_id, uniqueness: { scope: :delphi_study_id }, allow_nil: true
  validate :qualifications_required_when_accepting_terms
  validate :delphi_participant_group_belongs_to_same_study

  scope :ordered, -> { order(:created_at) }
  scope :real, -> { where(test: false) }
  scope :test_participants, -> { where(test: true) }

  def registered?
    user_id.present?
  end

  def terms_accepted?
    terms_accepted_at.present?
  end

  def response_for(statement)
    delphi_responses.find_by(delphi_statement_id: statement.id)
  end

  def finalized_round?(round)
    round.present? && last_finalized_round_id == round.id
  end

  def completed_current_round?(round)
    active? && finalized_round?(round)
  end

  def round_access_count_for(round)
    round.present? && last_accessed_round_id == round.id ? round_access_count : 0
  end

  def track_round_access!(round)
    if last_accessed_round_id == round.id
      increment!(:round_access_count)
    else
      update!(last_accessed_round_id: round.id, round_access_count: 1)
    end
  end

  PRETEST_LINK_LIFETIME = 1.hour

  def pretest_expired?
    test? && (invited_at.blank? || invited_at < PRETEST_LINK_LIFETIME.ago)
  end

  def refresh_pretest_access!
    return unless test?

    generate_token
    self.invited_at = Time.current
    self.last_finalized_round_id = nil
    save!(validate: false)
  end

  private

  def copy_registered_user_details
    return unless user

    self.name = user.name if name.blank?
    self.email = user.email if email.blank?
  end

  def generate_token
    loop do
      self.token = SecureRandom.urlsafe_base64(24)
      break unless self.class.exists?(token: token)
    end
  end

  def assign_invited_at
    self.invited_at ||= Time.current
  end

  def qualifications_required_when_accepting_terms
    errors.add(:qualifications, :blank) if terms_accepted_at.present? && qualifications.blank?
  end

  def delphi_participant_group_belongs_to_same_study
    return if delphi_participant_group.blank?

    errors.add(:delphi_participant_group, :invalid) if delphi_participant_group.delphi_study_id != delphi_study_id
  end

  def notify_invited
    return if email.blank? || test?

    DelphiParticipantMailer.invitation(self).deliver_now
  rescue StandardError => e
    Rails.logger.error("DelphiParticipant##{id} notify_invited failed: #{e.message}")
  end
end
