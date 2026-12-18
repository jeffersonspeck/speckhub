class ReadingCircle < ApplicationRecord
  include SafeAttachments

  belongs_to :research_project
  belongs_to :user

  has_many :reading_circle_participants, dependent: :destroy
  has_many :reading_circle_analyses, through: :reading_circle_participants

  # The text(s) the participants are asked to read.
  has_many_attached :files
  validates_safe_attachments :files, max_size: 25.megabytes

  enum :status, { open: 0, closed: 1 }

  before_validation :apply_defaults, on: :create
  before_validation :generate_public_token, on: :create

  validates :title, presence: true, length: { maximum: 160 }
  validates :public_token, presence: true, uniqueness: true

  scope :ordered, -> { order(created_at: :desc) }

  def active_participants
    reading_circle_participants.where.not(status: :removed)
  end

  # Analyses already sent, in the order participants joined, so "Participante N" stays stable.
  def submitted_participants
    active_participants.where.not(submitted_at: nil).ordered
  end

  def accepting_analyses?
    open?
  end

  def close!(conclusion_text)
    update!(status: :closed, conclusion: conclusion_text, closed_at: Time.current)
  end

  def reopen!
    update!(status: :open, closed_at: nil)
  end

  # A stable "Participante N" number for anonymized output, based on the order people joined.
  def anonymized_participant_number(participant)
    @anonymized_participant_numbers ||= active_participants.ordered.pluck(:id).each_with_index.to_h { |id, index| [id, index + 1] }
    @anonymized_participant_numbers[participant.id]
  end

  private

  def apply_defaults
    self.user ||= research_project&.user
  end

  def generate_public_token
    loop do
      self.public_token = SecureRandom.urlsafe_base64(16)
      break unless self.class.exists?(public_token: public_token)
    end
  end
end
