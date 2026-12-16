module Sluggable
  extend ActiveSupport::Concern

  included do
    before_validation :ensure_slug
    validates :slug, presence: true, uniqueness: { case_sensitive: false },
                      format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  end

  private

  def ensure_slug
    return if slug.present?

    base = slug_source.to_s.parameterize.presence || self.class.name.parameterize
    candidate = base
    suffix = 2
    while self.class.where.not(id: id).exists?(slug: candidate)
      candidate = "#{base}-#{suffix}"
      suffix += 1
    end
    self.slug = candidate
  end
end
