class DelphiStatement < ApplicationRecord
  belongs_to :delphi_round
  belongs_to :previous_statement, class_name: "DelphiStatement", optional: true

  has_many :delphi_responses, dependent: :destroy
  has_many :delphi_statement_edits, -> { ordered }, dependent: :destroy

  enum :origin, { seed: 0, participant_suggested: 1 }

  validates :body, presence: true

  scope :ordered, -> { order(:position, :id) }

  # Só é seguro editar o texto (ou as anotações internas) de uma proposição enquanto
  # nenhum participante ainda registrou uma resposta com nota para ela, para não
  # invalidar julgamentos já emitidos sobre o texto anterior.
  def editable?
    !delphi_round.closed? && delphi_responses.real.where.not(score: nil).none?
  end

  # Consenso operacionalizado por duas medidas comumente usadas na literatura Delphi:
  # percentual de respostas a até 1 ponto da mediana, e amplitude interquartílica (IQR) como dispersão.
  # Respostas do participante de pré-teste (validação do instrumento) são sempre excluídas.
  # participant_ids, quando informado, restringe o cálculo às respostas desse grupo de
  # participantes (por exemplo, um grupo criado para totalizar um subconjunto do painel).
  def statistics(participant_ids: nil)
    scored_responses = delphi_responses.real.where.not(score: nil)
    scored_responses = scored_responses.where(delphi_participant_id: participant_ids) if participant_ids
    scores = scored_responses.order(:score).pluck(:score)
    return { mean: nil, median: nil, std_dev: nil, iqr: nil, percent_agreement: nil, consensus_reached: false } if scores.empty?

    mean = scores.sum.to_f / scores.size
    median = median_of(scores)
    variance = scores.sum { |score| (score - mean)**2 } / scores.size.to_f
    agreement = (scores.count { |score| (score - median).abs <= 1 }.to_f / scores.size) * 100
    threshold = delphi_round.delphi_study.consensus_threshold

    {
      mean: mean.round(2),
      median: median.round(2),
      std_dev: Math.sqrt(variance).round(2),
      iqr: (percentile(scores, 75) - percentile(scores, 25)).round(2),
      percent_agreement: agreement.round(1),
      consensus_reached: agreement >= threshold
    }
  end

  def compute_statistics!
    stats = statistics
    update!(
      mean_score: stats[:mean],
      median_score: stats[:median],
      std_dev: stats[:std_dev],
      iqr: stats[:iqr],
      percent_agreement: stats[:percent_agreement],
      consensus_reached: stats[:consensus_reached]
    )
  end

  def response_rate
    total = delphi_round.delphi_study.active_participants.count
    return 0 if total.zero?

    (delphi_responses.real.where.not(score: nil).count.to_f / total * 100).round
  end

  private

  def median_of(sorted)
    mid = sorted.size / 2
    sorted.size.odd? ? sorted[mid].to_f : (sorted[mid - 1] + sorted[mid]) / 2.0
  end

  def percentile(sorted, pct)
    return sorted.first.to_f if sorted.size == 1

    rank = (pct / 100.0) * (sorted.size - 1)
    lower = sorted[rank.floor]
    upper = sorted[rank.ceil]
    lower + (upper - lower) * (rank - rank.floor)
  end
end
