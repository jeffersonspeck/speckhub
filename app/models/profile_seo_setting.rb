class ProfileSeoSetting < ApplicationRecord
  ALLOWED_TOKENS = %w[name headline bio site_name].freeze

  belongs_to :updated_by, class_name: "User", optional: true

  validates :site_name, :title_template, :description_template, presence: true
  validate :templates_only_use_allowed_tokens

  def self.current
    first_or_create!
  end

  def title_for(user:, profile:)
    render_template(title_template, user: user, profile: profile).truncate(70)
  end

  def description_for(user:, profile:)
    plain_text(render_template(description_template, user: user, profile: profile)).squish.truncate(160)
  end

  private

  def render_template(template, user:, profile:)
    template % {
      name: user.name.presence || user.email,
      headline: profile.headline.to_s,
      bio: profile.bio.to_s,
      site_name: site_name
    }
  end

  def plain_text(content)
    ActionView::Base.full_sanitizer.sanitize(content.to_s)
  end

  def templates_only_use_allowed_tokens
    [title_template, description_template].compact.each do |template|
      unknown_tokens = template.scan(/%\{([^}]+)\}/).flatten - ALLOWED_TOKENS
      errors.add(:base, :invalid) if unknown_tokens.any?
    end
  end
end
