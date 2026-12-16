class SeedHelpContents < ActiveRecord::Migration[8.1]
  CONTENT = {
    "certificate_elements" => {
      "pt-BR" => { title: "Elementos", body: "Catálogo de campos dinâmicos (nome do participante, data, assinaturas, QR Code de validação etc.) disponíveis para posicionar no editor visual dos modelos de certificado. Só administradores da plataforma podem criar, editar ou remover elementos; os demais usuários apenas os visualizam ao montar um modelo." },
      "en" => { title: "Elements", body: "Catalog of dynamic fields (participant name, date, signatures, validation QR code, etc.) available to position in the certificate template visual editor. Only platform administrators can create, edit or remove elements; other users can only view them while building a template." }
    },
    "certificate_templates" => {
      "pt-BR" => { title: "Modelos de certificado", body: "Crie e edite os modelos visuais usados para emitir certificados: envie a imagem de fundo, posicione os elementos (nome, data, assinatura, QR Code) e defina se o modelo pode ser reutilizado por outras instituições." },
      "en" => { title: "Certificate templates", body: "Create and edit the visual templates used to issue certificates: upload the background image, position the elements (name, date, signature, QR code) and decide whether the template can be reused by other institutions." }
    },
    "certificates" => {
      "pt-BR" => { title: "Certificados", body: "Lista os certificados configurados por evento da instituição, mostrando o modelo usado e a data de configuração. A partir daqui você acessa e ajusta a configuração de emissão de cada evento." },
      "en" => { title: "Certificates", body: "Lists the certificates configured per event of the institution, showing the template used and the configuration date. From here you access and adjust the issuing setup of each event." }
    },
    "companies" => {
      "pt-BR" => { title: "Instituições", body: "Lista as instituições que você criou ou às quais está vinculado. Pesquise por nome, entre em uma instituição existente ou solicite vínculo; quem tem leitura global visualiza todas as instituições da plataforma." },
      "en" => { title: "Institutions", body: "Lists the institutions you created or belong to. Search by name, switch into an existing institution or request membership; users with global read access can see every institution on the platform." }
    },
    "company_events" => {
      "pt-BR" => { title: "Eventos", body: "Cadastre e gerencie os eventos da instituição selecionada: dados gerais, local, datas, publicação e finalização. A partir de um evento você também configura o certificado e acompanha as inscrições." },
      "en" => { title: "Events", body: "Create and manage the events of the selected institution: general details, venue, dates, publishing and finishing. From an event you also configure its certificate and track registrations." }
    },
    "events" => {
      "pt-BR" => { title: "Eventos", body: "Cadastre e gerencie os eventos da instituição selecionada: dados gerais, local, datas, publicação e finalização. A partir de um evento você também configura o certificado e acompanha as inscrições." },
      "en" => { title: "Events", body: "Create and manage the events of the selected institution: general details, venue, dates, publishing and finishing. From an event you also configure its certificate and track registrations." }
    },
    "company_links" => {
      "pt-BR" => { title: "Links e QR Codes", body: "Gere links encurtados e QR Codes rastreáveis para a instituição, com contagem de acessos. Use para divulgar eventos, materiais ou páginas externas com controle de cliques." },
      "en" => { title: "Links and QR Codes", body: "Generate shortened links and trackable QR codes for the institution, with an access counter. Use them to promote events, materials or external pages while tracking clicks." }
    },
    "links" => {
      "pt-BR" => { title: "Links", body: "Gere links encurtados e QR Codes rastreáveis para a instituição, com contagem de acessos. Use para divulgar eventos, materiais ou páginas externas com controle de cliques." },
      "en" => { title: "Links", body: "Generate shortened links and trackable QR codes for the institution, with an access counter. Use them to promote events, materials or external pages while tracking clicks." }
    },
    "company_relationships" => {
      "pt-BR" => { title: "Estrutura institucional", body: "Gerencie relações entre instituições (matriz/filial, parcerias etc.), enviando e respondendo solicitações de vínculo entre a instituição atual e outras instituições da plataforma." },
      "en" => { title: "Institutional structure", body: "Manage relationships between institutions (parent/branch, partnerships, etc.) by sending and responding to linking requests between the current institution and others on the platform." }
    },
    "company_roles" => {
      "pt-BR" => { title: "Cargos institucionais", body: "Crie os cargos usados dentro da instituição (ex.: Professor, Secretaria) e, na tela de Permissões do cargo, defina o que cada um pode visualizar, listar, editar ou excluir em cada módulo." },
      "en" => { title: "Institutional roles", body: "Create the roles used within the institution (e.g. Teacher, Front desk) and, on the role permissions screen, define what each one can view, list, edit or delete in every module." }
    },
    "company_settings" => {
      "pt-BR" => { title: "Configurações da instituição", body: "Dados cadastrais da instituição: nome, documento, endereço, contato e logotipo — a logo é usada nos certificados emitidos e nos PDFs exportados. Só quem criou a instituição ou tem a permissão desta rotina pode editar ou excluir os dados." },
      "en" => { title: "Institution settings", body: "The institution's registration data: name, document, address, contact and logo — the logo is used on issued certificates and exported PDFs. Only the institution's creator or someone with permission on this routine can edit or delete this data." }
    },
    "company_users" => {
      "pt-BR" => { title: "Vínculos institucionais", body: "Gerencie quem faz parte da instituição: convide pessoas, aceite ou recuse solicitações de entrada, defina o cargo de cada membro e remova vínculos quando necessário." },
      "en" => { title: "Institutional memberships", body: "Manage who belongs to the institution: invite people, accept or decline join requests, set each member's role and remove memberships when needed." }
    },
    "content_reports" => {
      "pt-BR" => { title: "Denúncias de conteúdo", body: "Fila de denúncias enviadas pelos usuários sobre discussões, comentários ou perfis. Moderadores revisam cada denúncia, registram a decisão tomada e marcam como analisada." },
      "en" => { title: "Content reports", body: "Queue of reports submitted by users about discussions, comments or profiles. Moderators review each report, record the decision taken and mark it as reviewed." }
    },
    "curriculum" => {
      "pt-BR" => { title: "Meu currículo", body: "Cadastre formações, experiências e credenciais no seu currículo pessoal — itens podem ser criados automaticamente a partir de inscrições aprovadas em eventos. Controle a visibilidade de cada item no seu perfil público." },
      "en" => { title: "My curriculum", body: "Register education, experience and credentials in your personal curriculum — items can be created automatically from approved event registrations. Control each item's visibility on your public profile." }
    },
    "curriculum_item_types" => {
      "pt-BR" => { title: "Tipos de item de currículo", body: "Cadastro global dos tipos disponíveis para os itens de currículo dos usuários (ex.: Curso, Palestra, Certificação). Gerenciado apenas por administradores da plataforma." },
      "en" => { title: "Curriculum item types", body: "Global catalog of the types available for users' curriculum items (e.g. Course, Talk, Certification). Managed only by platform administrators." }
    },
    "discover" => {
      "pt-BR" => { title: "Descobrir", body: "Explore pessoas, instituições e eventos públicos da plataforma, com busca por nome. A tela também mostra convites institucionais pendentes e as instituições que você já criou ou integra." },
      "en" => { title: "Discover", body: "Explore people, institutions and public events on the platform, with search by name. The screen also shows pending institutional invitations and the institutions you already created or belong to." }
    },
    "discussions" => {
      "pt-BR" => { title: "Discussões", body: "Espaço de fóruns da comunidade: crie tópicos, comente e filtre por status ou período. Autores podem editar ou excluir suas próprias discussões; moderadores podem gerenciar qualquer uma." },
      "en" => { title: "Discussions", body: "Community forum space: create topics, comment and filter by status or period. Authors can edit or delete their own discussions; moderators can manage any of them." }
    },
    "event_participants" => {
      "pt-BR" => { title: "Inscrições", body: "Acompanhe as inscrições dos eventos que você gerencia: aprove ou recuse participantes, receba anexos e emita o certificado individual de quem foi aprovado em um evento já finalizado." },
      "en" => { title: "Registrations", body: "Track registrations of the events you manage: approve or decline participants, receive attachments and issue the individual certificate for anyone approved in a finished event." }
    },
    "events_public" => {
      "pt-BR" => { title: "Explorar eventos", body: "Vitrine pública dos eventos publicados e abertos, com busca e filtro por data. Não é necessário vínculo com a instituição organizadora para visualizar." },
      "en" => { title: "Explore events", body: "Public showcase of published, open events, with search and date filtering. No membership with the organizing institution is required to browse it." }
    },
    "journey" => {
      "pt-BR" => { title: "Central da jornada", body: "Painel pessoal que resume sua trajetória: currículo, pesquisas, categorias da jornada e inscrições elegíveis para virar item de currículo — tudo reunido em um só lugar." },
      "en" => { title: "Journey center", body: "Personal dashboard summarizing your path: curriculum, research, journey categories and registrations eligible to become curriculum items — all gathered in one place." }
    },
    "journey_categories" => {
      "pt-BR" => { title: "Categorias da jornada", body: "Crie categorias personalizadas para organizar seus itens de currículo e projetos de pesquisa (ex.: Extensão, Pesquisa, Formação complementar) e reordene-as conforme sua prioridade." },
      "en" => { title: "Journey categories", body: "Create custom categories to organize your curriculum items and research projects (e.g. Outreach, Research, Continuing education) and reorder them by priority." }
    },
    "membership_mine" => {
      "pt-BR" => { title: "Meus vínculos", body: "Lista as instituições às quais você está vinculado (aceito, pendente ou recusado) e permite solicitar entrada em uma instituição ou responder a convites recebidos." },
      "en" => { title: "My memberships", body: "Lists the institutions you are linked to (accepted, pending or declined) and lets you request to join an institution or respond to invitations received." }
    },
    "my_certificates" => {
      "pt-BR" => { title: "Meus certificados", body: "Consulte os certificados recebidos por participar de eventos finalizados e aprovados, com opção de visualizar e baixar cada um." },
      "en" => { title: "My certificates", body: "Browse the certificates you received for participating in finished, approved events, with the option to view and download each one." }
    },
    "my_profile" => {
      "pt-BR" => { title: "Meu perfil", body: "Visualize como o seu perfil público aparece para outras pessoas: currículo, pesquisas e demais informações, respeitando as configurações de privacidade da sua jornada." },
      "en" => { title: "My profile", body: "Preview how your public profile looks to other people: curriculum, research and other information, respecting your journey's privacy settings." }
    },
    "platform_rules" => {
      "pt-BR" => { title: "Regras da plataforma", body: "Parâmetros globais de funcionamento do sistema (ex.: limite de eventos por instituição, permitir criação de novos eventos), ativados, desativados ou ajustados apenas por administradores." },
      "en" => { title: "Platform rules", body: "Global system operating parameters (e.g. event limit per institution, allowing new events to be created), turned on, off or adjusted only by administrators." }
    },
    "profile_link_types" => {
      "pt-BR" => { title: "Tipos de link de perfil", body: "Cadastro global dos tipos de link externo que os usuários podem adicionar ao perfil público (ex.: LinkedIn, Lattes, site pessoal)." },
      "en" => { title: "Profile link types", body: "Global catalog of the external link types users can add to their public profile (e.g. LinkedIn, Lattes, personal website)." }
    },
    "profile_seo_settings" => {
      "pt-BR" => { title: "SEO dos perfis", body: "Configurações globais de SEO aplicadas às páginas públicas da plataforma: título, descrição, palavras-chave, imagem padrão e permissão de indexação por buscadores." },
      "en" => { title: "Profile SEO", body: "Global SEO settings applied to the platform's public pages: title, description, keywords, default image and search engine indexing permission." }
    },
    "research_portfolios" => {
      "pt-BR" => { title: "Projetos", body: "Organize seus projetos de pesquisa em portfólios por área ou tipo, associando a cada portfólio os projetos de pesquisa relacionados." },
      "en" => { title: "Research portfolios", body: "Organize your research projects into portfolios by area or type, associating each portfolio with its related research projects." }
    },
    "research_project_types" => {
      "pt-BR" => { title: "Tipos de projeto de pesquisa", body: "Cadastro global dos tipos disponíveis para classificar projetos de pesquisa (ex.: Iniciação Científica, Extensão). Gerenciado apenas por administradores." },
      "en" => { title: "Research project types", body: "Global catalog of the types available to classify research projects (e.g. Undergraduate research, Outreach). Managed only by administrators." }
    },
    "research_projects" => {
      "pt-BR" => { title: "Pesquisas e artigos", body: "Cadastre e acompanhe seus projetos de pesquisa: atualizações, colaboradores, arquivos anexos e visibilidade (privado, restrito a colaboradores ou público)." },
      "en" => { title: "Research and publications", body: "Register and track your research projects: updates, collaborators, attached files and visibility (private, restricted to collaborators or public)." }
    },
    "timeline" => {
      "pt-BR" => { title: "Timeline", body: "Feed cronológico com as novidades das pessoas e instituições que você segue: novos projetos, atualizações, itens de currículo, discussões e eventos." },
      "en" => { title: "Timeline", body: "Chronological feed with updates from the people and institutions you follow: new projects, updates, curriculum items, discussions and events." }
    },
    "users" => {
      "pt-BR" => { title: "Usuários", body: "Cadastro global de todos os usuários da plataforma: pesquise, edite perfil e papel de acesso, bloqueie ou desbloqueie o login e ative/desative contas." },
      "en" => { title: "Users", body: "Global directory of every user on the platform: search, edit profile and access role, lock or unlock login and activate/deactivate accounts." }
    }
  }.freeze

  def up
    CONTENT.each do |key, locales|
      locales.each do |locale, attrs|
        next if HelpContent.exists?(key: key, locale: locale)

        HelpContent.create!(key: key, locale: locale, title: attrs[:title], body: attrs[:body], published: true)
      end
    end
  end

  def down
    CONTENT.each_key do |key|
      CONTENT[key].each_key do |locale|
        HelpContent.find_by(key: key, locale: locale)&.destroy
      end
    end
  end
end
