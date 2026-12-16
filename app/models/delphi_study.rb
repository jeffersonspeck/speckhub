class DelphiStudy < ApplicationRecord
  DEFAULT_CONSENT_TERMS = <<~HTML.strip
    <p>Você está sendo convidado(a) a participar, como especialista, desta pesquisa conduzida com a técnica Delphi. Sua participação é voluntária: você pode aceitar, recusar ou desistir a qualquer momento, sem qualquer prejuízo.</p>
    <p>Suas respostas em cada rodada são anônimas para os demais participantes do painel. Apenas o pesquisador responsável tem acesso à sua identidade, para fins de acompanhamento da sua evolução entre as rodadas.</p>
    <p>Ao aceitar, pedimos que você descreva brevemente sua formação ou experiência relacionada ao tema, para que o pesquisador possa documentar a composição e a qualificação do painel de especialistas.</p>
    <p>Os dados coletados serão utilizados exclusivamente para os fins desta pesquisa.</p>
  HTML

  belongs_to :research_project
  belongs_to :user

  has_many :delphi_participants, dependent: :destroy
  has_many :delphi_participant_groups, dependent: :destroy
  has_many :delphi_rounds, -> { order(:number) }, dependent: :destroy, inverse_of: :delphi_study

  enum :variant, { classic: 0, modified: 1, policy: 2, real_time: 3, fuzzy: 4 }
  enum :status, { draft: 0, in_progress: 1, completed: 2, archived: 3 }

  before_validation :apply_defaults, on: :create
  before_validation :generate_public_token, on: :create
  before_validation :normalize_scale_legends

  validates :title, presence: true, length: { maximum: 160 }
  validates :consensus_threshold, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 100 }
  validates :scale_min, :scale_max, numericality: { only_integer: true }
  validates :max_rounds, numericality: { only_integer: true, greater_than: 0 }, allow_blank: true
  validates :public_token, presence: true, uniqueness: true
  validate :scale_range_valid
  validate :estimated_date_range_valid

  scope :ordered, -> { order(created_at: :desc) }

  def current_round
    delphi_rounds.find_by(status: DelphiRound.statuses[:open]) || delphi_rounds.order(:number).last
  end

  def next_round_number
    (delphi_rounds.maximum(:number) || 0) + 1
  end

  def active_participants
    delphi_participants.real.where(status: %i[invited active])
  end

  def max_rounds_reached?
    max_rounds.present? && delphi_rounds.count >= max_rounds
  end

  def closed_rounds
    delphi_rounds.where(status: DelphiRound.statuses[:closed]).order(:number)
  end

  def closed_for_participants?
    completed? || archived?
  end

  def scale_values
    (scale_min..scale_max).to_a
  end

  def scale_legend_for(value)
    scale_legends[value.to_s].presence
  end

  private

  def generate_public_token
    loop do
      self.public_token = SecureRandom.urlsafe_base64(16)
      break unless self.class.exists?(public_token: public_token)
    end
  end

  def apply_defaults
    self.user ||= research_project&.user
    self.consensus_threshold ||= 70
    self.scale_min ||= 1
    self.scale_max ||= 5
  end

  def scale_range_valid
    return if scale_min.blank? || scale_max.blank?

    errors.add(:scale_max, :greater_than_min) if scale_max <= scale_min
  end

  def estimated_date_range_valid
    return if estimated_start_date.blank? || estimated_end_date.blank?

    errors.add(:estimated_end_date, :before_start) if estimated_end_date < estimated_start_date
  end

  def normalize_scale_legends
    return if scale_min.blank? || scale_max.blank?

    valid_keys = (scale_min..scale_max).map(&:to_s)
    self.scale_legends = (scale_legends || {}).slice(*valid_keys).compact_blank
  end
end
