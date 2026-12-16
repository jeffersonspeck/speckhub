class PlatformRule < ApplicationRecord
  RULES = {
    "company_creation_enabled" => {
      name: "Criação de instituições",
      description: "Permite que usuários criem novas instituições.",
      value_type: "boolean",
      default: "true"
    },
    "event_creation_enabled" => {
      name: "Criação de eventos",
      description: "Permite a criação de novos eventos e experiências educacionais.",
      value_type: "boolean",
      default: "true"
    },
    "event_registration_enabled" => {
      name: "Novas inscrições",
      description: "Permite que participantes realizem novas inscrições.",
      value_type: "boolean",
      default: "true"
    },
    "certificate_issuance_enabled" => {
      name: "Emissão de certificados",
      description: "Permite a emissão de certificados pelos participantes.",
      value_type: "boolean",
      default: "true"
    },
    "max_companies_per_user" => {
      name: "Limite de instituições por usuário",
      description: "Quantidade máxima de instituições que um usuário comum pode criar.",
      value_type: "integer",
      default: "1"
    },
    "max_events_per_company" => {
      name: "Limite de eventos por instituição",
      description: "Quantidade máxima de eventos por instituição para usuários comuns.",
      value_type: "integer",
      default: "20"
    }
  }.freeze

  belongs_to :updated_by, class_name: "User", optional: true

  validates :key, presence: true, uniqueness: true, inclusion: { in: RULES.keys }
  validates :name, :value, :value_type, presence: true
  validate :value_matches_type

  scope :ordered, -> { order(:name) }

  def self.ensure_defaults!
    RULES.each do |key, definition|
      rule = find_or_initialize_by(key: key)
      rule.name = definition[:name]
      rule.description = definition[:description]
      rule.value_type = definition[:value_type]
      rule.value ||= definition[:default]
      rule.save!
    end
  end

  def self.enabled?(key)
    rule = find_by(key: key.to_s)
    return boolean_default(key) unless rule&.active?

    ActiveModel::Type::Boolean.new.cast(rule.value)
  end

  def self.integer(key)
    rule = find_by(key: key.to_s)
    value = rule&.active? ? rule.value : RULES.fetch(key.to_s)[:default]
    value.to_i
  end

  def boolean?
    value_type == "boolean"
  end

  def integer?
    value_type == "integer"
  end

  def localized_name
    I18n.t("app.platform_rules.rules.#{key}.name", default: name)
  end

  def localized_description
    I18n.t("app.platform_rules.rules.#{key}.description", default: description)
  end

  private

  def self.boolean_default(key)
    ActiveModel::Type::Boolean.new.cast(RULES.fetch(key.to_s)[:default])
  end

  def value_matches_type
    return if value.blank?

    if boolean? && !%w[true false 1 0].include?(value.to_s)
      errors.add(:value, :invalid_boolean)
    elsif integer? && (!value.to_s.match?(/\A\d+\z/) || value.to_i.negative?)
      errors.add(:value, :invalid_integer)
    end
  end
end
