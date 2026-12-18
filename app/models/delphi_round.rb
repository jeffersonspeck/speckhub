class DelphiRound < ApplicationRecord
  belongs_to :delphi_study

  has_many :delphi_statements, -> { order(:position, :id) }, dependent: :destroy, inverse_of: :delphi_round
  has_many :delphi_responses, through: :delphi_statements

  enum :status, { draft: 0, open: 1, closed: 2 }

  before_validation :assign_number, on: :create

  validates :number, presence: true, uniqueness: { scope: :delphi_study_id }
  validate :estimated_date_range_valid

  scope :ordered, -> { order(:number) }

  def open!
    update!(status: :open, opened_at: Time.current)
    delphi_study.update!(status: :in_progress) if delphi_study.draft?
  end

  def response_progress(participant_ids: nil)
    participants = delphi_study.active_participants
    participants = participants.where(id: participant_ids) if participant_ids
    expected = participants.count * delphi_statements.count
    return [0, 0] if expected.zero?

    responses = delphi_responses.real.where.not(score: nil)
    responses = responses.where(delphi_participant_id: participant_ids) if participant_ids
    [responses.count, expected]
  end

  ParticipantStatus = Struct.new(:participant, :responded_count, :total, :completed, :access_count) do
    def completed?
      completed
    end
  end

  def participant_statuses
    statement_ids = delphi_statements.pluck(:id)

    delphi_study.active_participants.ordered.map do |participant|
      responded_count = participant.delphi_responses.where(delphi_statement_id: statement_ids).where.not(score: nil).count
      ParticipantStatus.new(participant, responded_count, statement_ids.size, participant.finalized_round?(self), participant.round_access_count_for(self))
    end
  end

  # Participants still expected to answer this round: invited or active, not test, and not finalized here.
  def pending_participants
    delphi_study.active_participants.where("last_finalized_round_id IS NULL OR last_finalized_round_id <> ?", id)
  end

  def close!
    transaction do
      delphi_statements.find_each(&:compute_statistics!)
      reached = delphi_statements.any? && delphi_statements.all?(&:consensus_reached?)
      update!(status: :closed, closed_at: Time.current, consensus_reached: reached)
    end
  end

  private

  def assign_number
    self.number ||= delphi_study&.next_round_number
  end

  def estimated_date_range_valid
    return if estimated_start_date.blank? || estimated_end_date.blank?

    errors.add(:estimated_end_date, :before_start) if estimated_end_date < estimated_start_date
  end
end
