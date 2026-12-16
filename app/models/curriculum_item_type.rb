class CurriculumItemType < ApplicationRecord
  SYSTEM_CODES = %w[external_certificate system_certificate event].freeze

  has_many :curriculum_items, dependent: :restrict_with_error

  before_validation :generate_code, on: :create
  before_destroy :prevent_system_type_destruction

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :code, presence: true, uniqueness: true, format: { with: /\A[a-z0-9_]+\z/ }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position, :name) }

  def self.default_type
    active.find_by(code: "external_certificate") || active.ordered.first || ordered.first
  end

  def system?
    code.in?(SYSTEM_CODES)
  end

  private

  def prevent_system_type_destruction
    return unless system?

    errors.add(:base, :invalid)
    throw :abort
  end

  def generate_code
    return if code.present? || name.blank?

    base = name.parameterize(separator: "_").presence || "tipo"
    candidate = base
    suffix = 2
    while self.class.exists?(code: candidate)
      candidate = "#{base}_#{suffix}"
      suffix += 1
    end
    self.code = candidate
  end
end
