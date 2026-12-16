class DelphiResponse < ApplicationRecord
  belongs_to :delphi_statement
  belongs_to :delphi_participant

  validates :delphi_participant_id, uniqueness: { scope: :delphi_statement_id }
  validates :score, numericality: { only_integer: true }, allow_nil: true

  # Exclui as respostas do participante de pré-teste (validação do instrumento), que nunca
  # devem contar para estatísticas, progresso ou resultados reais do estudo.
  scope :real, -> { joins(:delphi_participant).merge(DelphiParticipant.real) }

  before_save :touch_submitted_at

  private

  def touch_submitted_at
    self.submitted_at = Time.current if score.present? || comment.present?
  end
end
