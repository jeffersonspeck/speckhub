class Certificate < ApplicationRecord
  require "prawn"
  require "rqrcode"

  belongs_to :event
  belongs_to :certificate_template
  has_many :curriculum_items, dependent: :nullify

  validates :event_id, uniqueness: { message: :already_configured }
  validate :template_belongs_to_event_company
  validate :event_must_be_finished, on: :create

  before_validation :set_issued_at, on: :create

  def validation_token_for(participant)
    raise ArgumentError, "Participante não pertence ao evento" unless participant.event_id == event_id

    self.class.validation_verifier.generate(
      { certificate_id: id, participant_id: participant.id },
      expires_in: 10.years
    )
  end

  def self.find_validation(token)
    data = validation_verifier.verify(token).with_indifferent_access
    certificate = includes(:event).find(data[:certificate_id])
    participant = certificate.event.event_participants.find(data[:participant_id])
    [certificate, participant]
  rescue ActiveSupport::MessageVerifier::InvalidSignature, ActiveRecord::RecordNotFound
    nil
  end

  def self.validation_verifier
    Rails.application.message_verifier(:certificate_validation)
  end

  class CertificateGenerator
    def self.generate(certificate_template, participant_name, total_hours, validation_url)
      layout = certificate_template.layout_structure

      Prawn::Document.generate("certificate.pdf") do |pdf|
        pdf.image certificate_template.certificate_background.download, at: [0, pdf.cursor], width: 600 if certificate_template.certificate_background.attached?
        pdf.text participant_name, size: layout["participant_name"]["font_size"], align: layout["participant_name"]["align"]

        qr = RQRCode::QRCode.new(validation_url)
        pdf.render_qr_code(qr, at: [layout["qrcode"]["x"], layout["qrcode"]["y"]], size: layout["qrcode"]["size"])
        pdf.text "Valide em: #{validation_url}", size: layout["validation_url"]["font_size"], align: layout["validation_url"]["align"]
      end
    end
  end

  private

  def set_issued_at
    self.issued_at ||= Time.current
  end

  def template_belongs_to_event_company
    return unless event && certificate_template
    return if certificate_template.company_id == event.company_id

    errors.add(:certificate_template, :wrong_company)
  end

  def event_must_be_finished
    return if event&.finished?

    errors.add(:event, :not_finished)
  end
end
