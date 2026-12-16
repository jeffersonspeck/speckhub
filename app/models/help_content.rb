class HelpContent < ApplicationRecord
  has_rich_text :body

  ADMIN_ONLY_KEYS = %w[
    users platform_rules curriculum_item_types research_project_types
    profile_link_types content_reports profile_seo_settings
  ].freeze

  DELPHI_FIELD_KEYS = %w[
    delphi_study_title delphi_study_objective delphi_study_description delphi_study_variant
    delphi_study_max_rounds delphi_study_scale_min delphi_study_scale_max delphi_study_scale_legends
    delphi_study_consensus_threshold delphi_study_stopping_criteria delphi_study_consent_terms
    delphi_participant_registered_user delphi_participant_name delphi_participant_email
    delphi_round_instructions delphi_round_judgment_question delphi_statement_body
  ].freeze

  ROUTINE_KEYS = (NavigationItem.keys + CompanyRolePermission::ROUTINES.keys + ADMIN_ONLY_KEYS + DELPHI_FIELD_KEYS).uniq.sort.freeze

  validates :key, presence: true
  validates :locale, presence: true, inclusion: { in: I18n.available_locales.map(&:to_s) }
  validates :key, uniqueness: { scope: :locale }
  validates :title, presence: true

  scope :published, -> { where(published: true) }
  scope :ordered, -> { order(:key, :locale) }

  def self.for(key, locale)
    published.find_by(key: key, locale: locale.to_s)
  end

  def localized_key
    nav_label_key = NavigationItem.find(key)&.label_key
    return I18n.t(nav_label_key) if nav_label_key

    I18n.t("app.company_role_permissions.routines.#{key}", default: key.humanize)
  end
end
