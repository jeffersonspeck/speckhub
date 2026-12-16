# The "About us" text, one record per language. Until it is edited, the text comes from the
# locale files.
class AboutContent < ApplicationRecord
  has_rich_text :body

  validates :locale, presence: true, uniqueness: true, inclusion: { in: I18n.available_locales.map(&:to_s) }
  validates :title, presence: true, length: { maximum: 160 }
  validates :body, presence: true

  def self.for(locale)
    find_or_initialize_by(locale: locale.to_s).tap do |content|
      next if content.persisted?

      content.title = I18n.t("about_us.default_title", locale: locale)
      content.body = I18n.t("about_us.default_body", locale: locale)
    end
  end

  def self.all_locales
    I18n.available_locales.map { |locale| self.for(locale) }
  end
end
