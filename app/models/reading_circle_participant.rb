class ReadingCircleParticipant < ApplicationRecord
  belongs_to :reading_circle
  belongs_to :user, optional: true

  has_one :reading_circle_analysis, dependent: :destroy

  # invited: added by the researcher (name + e-mail, gets an e-mail with the personal link).
  # open_link: joined by themselves through the circle's shared link.
  enum :source, { invited: 0, open_link: 1 }
  enum :status, { pending: 0, active: 1, removed: 2 }

  before_validation :copy_registered_user_details
  before_validation :generate_token, on: :create
  before_validation :assign_invited_at, on: :create
  after_create_commit :notify_invited

  validates :name, presence: true, length: { maximum: 160 }
  validates :email, presence: true, if: :invited?
  validates :email, length: { maximum: 255 }, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :token, presence: true, uniqueness: true
  validates :user_id, uniqueness: { scope: :reading_circle_id }, allow_nil: true

  scope :ordered, -> { order(:created_at, :id) }

  def registered?
    user_id.present?
  end

  def submitted?
    submitted_at.present?
  end

  def analysis
    reading_circle_analysis || build_reading_circle_analysis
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

  def notify_invited
    return unless invited? && email.present?

    ReadingCircleMailer.invitation(self).deliver_now
  rescue StandardError => e
    Rails.logger.error("ReadingCircleParticipant##{id} notify_invited failed: #{e.message}")
  end
end
