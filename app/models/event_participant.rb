class EventParticipant < ApplicationRecord
  mount_uploaders :attachments, AttachmentUploader
  belongs_to :event
  belongs_to :user
  has_many :curriculum_items, foreign_key: :source_event_participant_id, dependent: :nullify

  validates :name, :document, :document_type, :email, presence: { message: "Obrigatório preencher" }
  validates :user_id, uniqueness: { scope: :event_id, message: "Já inscrito no evento" }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, message: "Formato de email inválido" }

  enum :document_type, { cpf: "CPF", cnpj: "CNPJ", passport: "Passport" }

  validate :must_be_registered_in_main_event, if: -> { event.is_subevent }

  def add_attachments(uploaded_files)
    uploaded_files = [uploaded_files] unless uploaded_files.is_a?(Array) # Garante que seja um array
    self.attachments += uploaded_files # Deixa o CarrierWave fazer o upload corretamente
    save
  end

  private

  def must_be_registered_in_main_event
    main_event = event.parent_events.first # Obtém o evento principal
    return if main_event.nil? # Se não houver evento principal, não há necessidade de validação

    unless EventParticipant.exists?(event: main_event, user: user)
      errors.add(:base, :main_event_required)
    end
  end  
end
