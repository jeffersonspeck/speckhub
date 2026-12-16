class ContributorRole < ApplicationRecord
  SYSTEM_CODES = %w[author].freeze

  has_many :research_contributors, dependent: :restrict_with_error

  before_validation :generate_code, on: :create
  before_destroy :prevent_system_role_destruction

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :code, presence: true, uniqueness: true, format: { with: /\A[a-z0-9_]+\z/ }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position, :name) }

  # Named "fallback_role", not "default_role" -- ActiveRecord::ConnectionHandling
  # already defines a class method called default_role (used for multi-DB
  # connection routing); overriding it causes infinite recursion in .new/.count.
  def self.fallback_role
    active.find_by(code: "author") || active.ordered.first
  end

  def system?
    code.in?(SYSTEM_CODES)
  end

  private

  def prevent_system_role_destruction
    return unless system?

    errors.add(:base, :invalid)
    throw :abort
  end

  def generate_code
    return if code.present? || name.blank?

    base = name.parameterize(separator: "_").presence || "funcao"
    candidate = base
    suffix = 2
    while self.class.exists?(code: candidate)
      candidate = "#{base}_#{suffix}"
      suffix += 1
    end
    self.code = candidate
  end
end
