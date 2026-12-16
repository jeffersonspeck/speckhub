# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

CertificateElement.create([
  # Elementos existentes no JSON
  { code: "logo", name: "Logotipo", description: "Logotipo da instituição.", active: true, is_textual: false, example_text: nil },
  { code: "signature_institution", name: "Assinatura da Instituição", description: "Área destinada à assinatura do responsável institucional.", active: true, is_textual: false, example_text: nil },
  { code: "signature_participant", name: "Assinatura do Participante", description: "Área destinada à assinatura do participante.", active: true, is_textual: false, example_text: nil },
  { code: "qrcode", name: "QRCode de Validação", description: "QRCode para validar o certificado online.", active: true, is_textual: false, example_text: nil },
  { code: "certificate_title", name: "Título do Certificado", description: "Título principal exibido no certificado.", active: true, is_textual: true, example_text: "Certificado de Conclusão" },
  { code: "event_name", name: "Nome do Evento", description: "Nome do evento ou curso realizado.", active: true, is_textual: true, example_text: "Curso de Programação Ruby on Rails" },
  { code: "instructors", name: "Instrutores", description: "Nome(s) dos instrutores do evento ou curso.", active: true, is_textual: true, example_text: "Prof. Carlos Almeida" },
  { code: "participant_name", name: "Nome do Participante", description: "Nome da pessoa que receberá o certificado.", active: true, is_textual: true, example_text: "João da Silva" },
  { code: "event_date", name: "Data do Evento", description: "Data em que o evento ou curso foi realizado.", active: true, is_textual: true, example_text: "10 de Fevereiro de 2025" },
  { code: "total_hours", name: "Carga Horária", description: "Quantidade total de horas do evento ou curso.", active: true, is_textual: true, example_text: "40 horas" },
  { code: "certificate_number", name: "Número do Certificado", description: "Código único do certificado.", active: true, is_textual: true, example_text: "CERT-2025-0001" },
  { code: "certificate_url", name: "URL do Certificado", description: "Link para acessar o certificado online.", active: true, is_textual: true, example_text: "https://certificados.meuapp.com/validar/0001" },
  { code: "reference_number", name: "Número de Referência", description: "Número de referência interna do certificado.", active: true, is_textual: true, example_text: "REF-2025-001" },

  # Elementos adicionais sugeridos
  { code: "institution_name", name: "Nome da Instituição", description: "Nome da instituição que está emitindo o certificado.", active: true, is_textual: true, example_text: "Universidade XYZ" },
  { code: "certificate_subtitle", name: "Subtítulo do Certificado", description: "Um subtítulo opcional para o certificado.", active: true, is_textual: true, example_text: "Certificado de Excelência" },
  { code: "certificate_description", name: "Descrição do Certificado", description: "Texto descritivo sobre o certificado.", active: true, is_textual: true, example_text: "Este certificado confirma que..." },
  { code: "issuer_name", name: "Nome do Emissor", description: "Nome da pessoa responsável pela emissão do certificado.", active: true, is_textual: true, example_text: "Dr. Pedro Fernandes" },
  { code: "issuer_role", name: "Cargo do Emissor", description: "Cargo do responsável pela emissão do certificado.", active: true, is_textual: true, example_text: "Diretor Acadêmico" },
  { code: "validation_link", name: "Link de Validação", description: "URL para verificar a autenticidade do certificado.", active: true, is_textual: true, example_text: "https://certificados.meuapp.com/validar" },
  { code: "city_state", name: "Cidade e Estado", description: "Localização da instituição emissora.", active: true, is_textual: true, example_text: "São Paulo - SP" },
  { code: "completion_date", name: "Data de Conclusão", description: "Data em que o participante concluiu o curso.", active: true, is_textual: true, example_text: "15 de Janeiro de 2025" },
  { code: "custom_message", name: "Mensagem Personalizada", description: "Mensagem opcional adicionada ao certificado.", active: true, is_textual: true, example_text: "O conhecimento é a chave para o sucesso!" },

  # Elementos visuais adicionais
  { code: "background_image", name: "Imagem de Fundo", description: "Imagem de fundo personalizada para o certificado.", active: true, is_textual: false, example_text: nil },
  { code: "institution_seal", name: "Selo da Instituição", description: "Selo oficial da instituição no certificado.", active: true, is_textual: false, example_text: nil },
  { code: "participant_photo", name: "Foto do Participante", description: "Foto do participante impressa no certificado.", active: true, is_textual: false, example_text: nil },
  { code: "additional_logo", name: "Logotipo Adicional", description: "Um logotipo extra opcional para o certificado.", active: true, is_textual: false, example_text: nil }
])

load Rails.root.join("db/seeds/curriculum_item_types.rb")
load Rails.root.join("db/seeds/profile_seo_setting.rb")
