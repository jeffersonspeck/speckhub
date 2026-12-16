class DelphiParticipantGroup < ApplicationRecord
  belongs_to :delphi_study

  has_many :delphi_participants, dependent: :nullify

  validates :name, presence: true, uniqueness: { scope: :delphi_study_id, case_sensitive: false }

  scope :ordered, -> { order(:name) }
end
