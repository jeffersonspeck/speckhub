class CertificateTemplate < ApplicationRecord
  belongs_to :company
  belongs_to :user, optional: true
  belongs_to :creator, class_name: "User", foreign_key: "created_by"

  mount_uploader :background_image, CertificateBackgroundImageUploader

  validates :name, :company, presence: true
  validate :valid_layout_structure

  def valid_layout_structure
    return if layout_structure.blank?

    begin
      layout_data = layout_structure.is_a?(String) ? JSON.parse(layout_structure) : layout_structure
    rescue JSON::ParserError
      errors.add(:layout_structure, :invalid_json)
      return
    end

    required_keys = %w[
      logo event_name event_date certificate_title certificate_number participant_name
      total_hours signature_institution signature_participant qrcode certificate_url
    ]
    missing_keys = required_keys - layout_data.keys
    errors.add(:layout_structure, "Faltando chaves: #{missing_keys.join(', ')}") if missing_keys.any?
  end
end
