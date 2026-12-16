class ImportJeffersonLattesProfile < ActiveRecord::Migration[8.1]
  LATTES_ID = "5616674695113828"
  USER_EMAIL = "jeffersonspeck@msn.com"

  class ImportedUser < ActiveRecord::Base
    self.table_name = "users"
  end

  class ImportedProfile < ActiveRecord::Base
    self.table_name = "journey_profiles"
  end

  class ImportedCategory < ActiveRecord::Base
    self.table_name = "journey_categories"
  end

  class ImportedCurriculumType < ActiveRecord::Base
    self.table_name = "curriculum_item_types"
  end

  class ImportedCurriculumItem < ActiveRecord::Base
    self.table_name = "curriculum_items"
  end

  class ImportedResearchProject < ActiveRecord::Base
    self.table_name = "research_projects"
  end

  def up
    user = ImportedUser.find_by(email: USER_EMAIL)
    return unless user

    user.update_columns(name: "Jefferson Rodrigo Speck", born: Date.new(1986, 8, 20), updated_at: Time.current)
    profile = import_profile(user)
    categories = import_categories(user)
    types = ImportedCurriculumType.where(code: %w[education course experience award publication other]).index_by(&:code)

    import_academic_education(user, categories.fetch("Formação acadêmica"), types.fetch("education"))
    import_complementary_education(user, categories.fetch("Formação complementar"), types.fetch("course"))
    import_experience(user, categories.fetch("Experiência profissional"), types.fetch("experience"))
    import_academic_service(user, categories.fetch("Atuação acadêmica"), types.fetch("other"))
    import_awards(user, categories.fetch("Prêmios e reconhecimentos"), types.fetch("award"))
    import_presentations(user, categories.fetch("Publicações"), types.fetch("publication"))
    import_research(user, categories.fetch("Publicações"))

    say "Currículo Lattes #{LATTES_ID} importado para #{user.email} (perfil #{profile.slug})."
  end

  def down
    user = ImportedUser.find_by(email: USER_EMAIL)
    return unless user

    ImportedCurriculumItem.where(user_id: user.id).where("credential_code LIKE ?", "LATTES-%").delete_all
    ImportedResearchProject.where(user_id: user.id).where("notes LIKE ?", "%LATTES #{LATTES_ID}%").delete_all
  end

  private

  def import_profile(user)
    profile = ImportedProfile.find_or_initialize_by(user_id: user.id)
    profile.slug ||= available_slug("jefferson-rodrigo-speck", profile.id)
    profile.assign_attributes(
      headline: "Pesquisador, professor e desenvolvedor de software",
      bio: <<~TEXT.squish,
        Pesquisador, desenvolvedor de software e docente do Ensino Superior, com mais de 20 anos de experiência em tecnologia.
        Doutorando em Informática pela UFPR e mestre em Ciência da Computação pela Unioeste, com formação interdisciplinar em
        Computação, Educação, Linguagens e Ciências Sociais Aplicadas. Atua no desenvolvimento de soluções web e mobile,
        arquitetura e engenharia de software, ciência de dados, inteligência artificial e bancos de dados. É professor na
        Faculdade Donaduzzi e pesquisador vinculado ao GTIE/Unioeste, investigando ontologias, processamento de linguagem
        natural, personalização de sistemas educacionais e tecnologias digitais na educação. Lattes: http://lattes.cnpq.br/#{LATTES_ID}.
        ORCID: https://orcid.org/0009-0009-3964-9185.
      TEXT
      public: true,
      show_email: true,
      show_institutions: true,
      show_research: true,
      show_curriculum: true,
      updated_at: Time.current
    )
    profile.created_at ||= Time.current
    profile.save!
    profile
  end

  def available_slug(base, current_id)
    candidate = base
    suffix = 2
    while ImportedProfile.where.not(id: current_id).exists?(slug: candidate)
      candidate = "#{base}-#{suffix}"
      suffix += 1
    end
    candidate
  end

  def import_categories(user)
    [
      ["Formação acadêmica", "#2563eb", 10],
      ["Formação complementar", "#0891b2", 20],
      ["Experiência profissional", "#059669", 30],
      ["Publicações", "#7c3aed", 40],
      ["Atuação acadêmica", "#d97706", 50],
      ["Prêmios e reconhecimentos", "#dc2626", 60]
    ].to_h do |name, color, position|
      category = ImportedCategory.find_or_initialize_by(user_id: user.id, name: name)
      category.assign_attributes(color: color, position: position, updated_at: Time.current)
      category.created_at ||= Time.current
      category.save!
      [name, category]
    end
  end

  def import_academic_education(user, category, item_type)
    records = [
      ["Doutorado em Informática", "Universidade Federal do Paraná (UFPR)", 2026, nil, "Doutorado em andamento. Orientador: Roberto Pereira. Coorientador: Clodis Boscarioli."],
      ["Mestrado em Ciência da Computação", "Universidade Estadual do Oeste do Paraná (Unioeste)", 2024, 2026, "OntoMI: Uma Ontologia Fundamentada na Teoria das Inteligências Múltiplas para Classificação Semântica de Recursos Educacionais. Orientador: Sidgley Camargo de Andrade. Coorientador: Clodis Boscarioli."],
      ["Especialização em Formação de Leitores e Escritores: Alfabetização Crítica", "Faculdade Unifahe", 2025, 2025, "Carga horária: 600h."],
      ["Especialização em Ciência de Dados", "Instituto Cesumar de Ciência, Tecnologia e Inovação (ICETI)", 2024, 2025, "Carga horária: 360h."],
      ["MBA em Planejamento Tributário", "Universidade Pitágoras Unopar Anhanguera", 2024, 2024, "Carga horária: 360h."],
      ["Especialização em Docência em Sistemas de Informação", "Universidade Pitágoras Unopar Anhanguera", 2023, 2023, "Carga horária: 360h."],
      ["Especialização em Análise, Projeto e Gerência de Sistemas", "Universidade Pitágoras Unopar Anhanguera", 2023, 2023, "Carga horária: 360h."],
      ["Licenciatura em Letras — Português e Inglês", "Faculdade Cidade Verde", 2022, 2025, "Trabalho de conclusão: Dinâmica de escrita de abstracts científicos para alunos de TCC."],
      ["Graduação em Ciências Contábeis", "Universidade Estadual do Oeste do Paraná (Unioeste)", 2006, 2010, "Trabalho de conclusão: Substituição tributária versus o conhecimento tributário dos empresários."]
    ]

    records.each_with_index do |(title, issuer, started, ended, description), index|
      upsert_curriculum(user, category, item_type, "LATTES-EDU-#{index + 1}", title, issuer, started, ended, description, 100 - index)
    end
  end

  def import_complementary_education(user, category, item_type)
    records = [
      ["Getting started with TensorFlow 2", "Imperial College London", 2025, 2025, 26],
      ["Fundamentos de IA do Google", "Google", 2025, 2025, 8],
      ["IBM AI Developer", "IBM", 2025, 2025, 96],
      ["IBM Data Science", "IBM", 2025, 2025, 160],
      ["Google Business Intelligence", "Google", 2025, 2025, 51],
      ["Google Cybersecurity", "Google", 2025, 2025, 124],
      ["Google Data Analytics", "Google", 2024, 2025, 153],
      ["IBM AI Engineering", "IBM", 2024, 2025, 150],
      ["Google Advanced Data Analytics", "Google", 2024, 2025, 158],
      ["Curso de Formação de Tutores", "ISEPE", 2024, 2024, 4],
      ["Contabilidade Tributária", "Anhanguera", 2023, 2023, 40],
      ["A tecnologia e outros paradigmas da gestão escolar", "Anhanguera", 2023, 2023, 40],
      ["Data Discovery, OLAP e visualização de dados", "Anhanguera", 2023, 2023, 40],
      ["Avaliação e intervenção pedagógica", "Anhanguera", 2023, 2023, 40],
      ["Adolescência e juventude: características e desafios", "Anhanguera", 2023, 2023, 40],
      ["Terapias complementares e alternativas", "Anhanguera", 2023, 2023, 40],
      ["Terceiro setor, voluntariado e responsabilidade social", "Anhanguera", 2023, 2023, 40],
      ["Alfabetização Científica e Letramento Científico", "Anhanguera", 2023, 2023, 40],
      ["Banco de dados não relacionais — NoSQL", "Anhanguera", 2023, 2023, 40],
      ["Arquiteturas e infraestruturas em nuvem", "Anhanguera", 2023, 2023, 40],
      ["Certificação Digital e Blockchain", "Anhanguera", 2023, 2023, 40],
      ["Python com Spark para ciência de dados", "Anhanguera", 2023, 2023, 40],
      ["Deep Learning", "Anhanguera", 2023, 2023, 40],
      ["BNCC e Competências Socioemocionais", "Anhanguera", 2023, 2023, 40],
      ["Andragogia", "Anhanguera", 2023, 2023, 40],
      ["C# — Poderosa Linguagem de Programação", "Udemy", 2023, 2023, 15],
      ["The Complete Ruby on Rails Developer Course", "Udemy", 2023, 2023, 48],
      ["Banco de Dados e SQL", "Udemy", 2023, 2023, 58],
      ["Algoritmos e Lógica de Programação", "Udemy", 2023, 2023, 30],
      ["Programação para Iniciantes", "Udemy", 2023, 2023, 21],
      ["Linguagem Ruby para Iniciantes", "Udemy", 2023, 2023, 19],
      ["Formação Front-end — HTML, CSS, JavaScript e React", "Udemy", 2023, 2023, 50],
      ["Documentação de APIs REST/RESTful", "Udemy", 2023, 2023, 5],
      ["Desenvolvedor Node.js e MongoDB", "Udemy", 2023, 2023, 15],
      ["TDD com Ruby on Rails, RSpec e Capybara", "Udemy", 2023, 2023, 15],
      ["PostgreSQL do básico ao avançado", "Udemy", 2023, 2023, 27],
      ["Introdução ao Sistema Operacional Linux", "Alfahelix", 2023, 2023, 2],
      ["SQL e PL/SQL no Oracle", "Udemy", 2023, 2023, 10],
      ["React: News App from Scratch to Deployment", "Udemy", 2023, 2023, 5],
      ["C# Completo — Programação Orientada a Objetos", "Udemy", 2023, 2023, 38],
      ["Git e GitHub", "EAD Education", 2023, 2023, 16],
      ["APIs REST/RESTful com Ruby on Rails", "Udemy", 2022, 2023, 12],
      ["Python: aplicativos multiplataforma", "Udemy", 2022, 2023, 38],
      ["C# Essencial", "Udemy", 2022, 2023, 5],
      ["The Complete Xamarin Developer Course", "Udemy", 2021, 2023, 27],
      ["Curso de Programação", "Udemy", 2017, 2017, 7]
    ]

    records.each_with_index do |(title, issuer, started, ended, hours), index|
      upsert_curriculum(user, category, item_type, "LATTES-COURSE-#{index + 1}", title, issuer, started, ended, "Carga horária: #{hours}h.", 50 - index)
    end
  end

  def import_experience(user, category, item_type)
    records = [
      ["Professor", "Faculdade Donaduzzi — Biopark Educação", 2025, nil, "Docência em Análise e Desenvolvimento de Sistemas, Ciência de Dados, Inteligência Artificial e Engenharia de Software, com atuação em desenvolvimento de software e bancos de dados."],
      ["Proprietário e desenvolvedor", "Technology and Cooperation Sistemas Ltda. (Techcoop)", 2014, nil, "Concepção e implementação de sistemas ERP, projetos web e mobile, automação de processos, arquitetura e desenvolvimento de soluções personalizadas."],
      ["Professor", "Faculdade de Ensino Superior de Marechal Cândido Rondon (ISEPE)", 2023, 2025, "Docência em desenvolvimento front-end e back-end, bancos de dados, contabilidade, administração e orientação de trabalhos de conclusão de curso."],
      ["Professor visitante — Compliance Tributário", "Centro Universitário Assis Gurgacz (FAG)", 2025, 2025, "Disciplina ministrada no MBA em Planejamento Tributário."]
    ]

    records.each_with_index do |(title, issuer, started, ended, description), index|
      upsert_curriculum(user, category, item_type, "LATTES-EXP-#{index + 1}", title, issuer, started, ended, description, 90 - index)
    end
  end

  def import_academic_service(user, category, item_type)
    records = [
      ["Clínica Psicológica Solidária", "Projeto de desenvolvimento concluído em 2024, conectando academia, associações e comunidade em um estudo de viabilidade de clínica psicológica."],
      ["Revisor — CIPIBPK", "Atuação como revisor em 2026."],
      ["Revisor — Encontro Paranaense de Tecnologia na Educação Matemática (EPTEM)", "Atuação como revisor desde 2025."],
      ["Revisor — EAICTI", "Encontro Anual de Iniciação Científica, Tecnológica e Inovação, 2025."],
      ["Orientação: Automação de Escritórios de Contabilidade", "Orientação de Luiz Fernando Sonntag Pappen e Keila Noronha, 2024."],
      ["Orientação: Conhecimento empresarial sobre PIS e COFINS", "Orientação de Josiane Gonçalves dos Santos, 2024."],
      ["Orientação: Práticas de recrutamento e seleção em PMEs", "Orientação de Camila Oberger L. Duarte e Estela Leticia Trento dos Santos, 2024."],
      ["Orientação: Análise das demonstrações contábeis do GAPA", "Orientação de Talisson Alan França Souza, 2023."],
      ["Banca: Automação de Escritórios de Contabilidade", "Participação em banca de TCC, Ciências Contábeis, 2024."],
      ["Banca: Conhecimento empresarial sobre PIS e COFINS", "Participação em banca de TCC, Ciências Contábeis, 2024."],
      ["Banca: Viabilidade de sistema fotovoltaico para piscicultura", "Participação em banca de TCC, Ciências Contábeis, 2024."],
      ["Banca: Controle financeiro do microempreendedor individual", "Participação em banca de TCC, Ciências Contábeis, 2024."],
      ["Banca: Rotatividade de pessoas em segmento industrial", "Participação em banca de TCC, Administração, 2024."],
      ["Banca: Pesquisa de clima organizacional e NPS", "Participação em banca de TCC, Administração, 2024."],
      ["Banca: Recrutamento e seleção em pequenas e médias empresas", "Participação em banca de TCC, Administração, 2024."],
      ["Banca: Demonstrações contábeis do GAPA", "Participação em banca de TCC, Ciências Contábeis, 2023."],
      ["Banca: O futuro do contador com a evolução da tecnologia", "Participação em banca de TCC, Ciências Contábeis, 2023."]
    ]

    records.each_with_index do |(title, description), index|
      year = description[/20\d{2}/].to_i
      upsert_curriculum(user, category, item_type, "LATTES-ACADEMIC-#{index + 1}", title, nil, year, year, description, 30 - index)
    end
  end

  def import_awards(user, category, item_type)
    records = [
      ["Menção honrosa no Workshop de Teses e Dissertações em Ontologias", "ONTOBRAS", 2025],
      ["Excelência Acadêmica — 2º semestre", "Faculdade Donaduzzi", 2025]
    ]
    records.each_with_index do |(title, issuer, year), index|
      upsert_curriculum(user, category, item_type, "LATTES-AWARD-#{index + 1}", title, issuer, year, year, nil, 95 - index)
    end
  end

  def import_presentations(user, category, item_type)
    records = [
      ["The use of the iStar Framework for modeling tax compliance programs", 2026, "Apresentação em congresso."],
      ["OntoMI: an ontology grounded in the Theory of Multiple Intelligences", 2025, "Apresentação no ONTOBRAS/WTDO."],
      ["Minecraft na Educação em Engenharia de Software", 2025, "Apresentação de trabalho em congresso."],
      ["Aplicações da Teoria das Inteligências Múltiplas em Ambientes Educacionais Digitais", 2025, "Apresentação em simpósio."],
      ["Tecnologias Digitais no Ensino nas Organizações", 2023, "Conferência ou palestra."]
    ]
    records.each_with_index do |(title, year, description), index|
      upsert_curriculum(user, category, item_type, "LATTES-PRESENTATION-#{index + 1}", title, nil, year, year, description, 40 - index)
    end
  end

  def import_research(user, category)
    records = [
      ["Chat, pode me ajudar a ensinar? Um Survey com Educadores sobre o Uso de Ferramentas de IA Generativas", "Hungaro, Alex Sandro; Speck, Jefferson Rodrigo; Marcolino, Anderson Silva", "Workshop sobre Educação em Computação (WEI)", 2026, "Trabalho completo em anais do XXXIV WEI, v. 34, p. 137–149."],
      ["The use of the iStar Framework for modeling tax compliance programs", "Speck, Jefferson Rodrigo; Andrade, Sidgley Camargo de; Santander, Victor Francisco Araya; Sorbar, F.", "Congresso Ibero-Americano em Engenharia de Software", 2026, "Trabalho completo nos anais do XXIX CIbSE, v. 29, p. 16–30."],
      ["Aplicações da Teoria das Inteligências Múltiplas em Ambientes Educacionais Digitais: uma revisão sistemática de literatura", "Speck, Jefferson Rodrigo; Andrade, Sidgley Camargo de; Boscarioli, Clodis", "Simpósio Brasileiro de Informática na Educação", 2025, "Trabalho completo nos anais do XXXVI SBIE, p. 643–663."],
      ["Minecraft na Educação em Engenharia de Software: um relato interdisciplinar de aprendizagem baseada em projetos", "Speck, Jefferson Rodrigo; Boscarioli, Clodis", "Workshop de Informática na Escola", 2025, "Trabalho completo nos anais do XXXI WIE, p. 154–164."],
      ["Ethics in Artificial Intelligence in Education: What Do Publications of the Brazilian Computer Society Reveal?", "Speck, Jefferson Rodrigo; Deliberalli, M.; Boscarioli, Clodis", "Conferência Internacional sobre Informática na Educação (TISE)", 2025, "Trabalho completo em Nuevas Ideas en Informática Educativa, v. 19, p. 316–325."],
      ["OntoMI: An ontology grounded in the theory of multiple intelligences for semantic classification of educational resources", "Speck, Jefferson Rodrigo; Andrade, Sidgley Camargo de; Boscarioli, Clodis", "ONTOBRAS/WTDO", 2025, "Resumo expandido publicado nos proceedings do 18th Seminar on Ontology Research in Brazil."],
      ["OntoMI: Uma Ontologia Fundamentada na Teoria das Inteligências Múltiplas para Classificação Semântica de Recursos Educacionais", "Jefferson Rodrigo Speck", "Universidade Estadual do Oeste do Paraná", 2026, "Dissertação de mestrado em Ciência da Computação."]
    ]

    records.each_with_index do |(title, authors, journal, year, summary), index|
      project = ImportedResearchProject.find_or_initialize_by(user_id: user.id, title: title)
      project.assign_attributes(
        journey_category_id: category.id,
        authors: authors,
        coauthors: authors,
        journal: journal,
        research_type: index == 5 ? "Resumo expandido" : (index == 6 ? "Dissertação" : "Trabalho completo em anais"),
        summary: summary,
        citation: "#{authors}. #{title}. #{journal}, #{year}.",
        notes: "Importado do Currículo LATTES #{LATTES_ID}.",
        status: 5,
        visibility: 2,
        priority: 100 - index,
        published_on: Date.new(year, 1, 1),
        updated_at: Time.current
      )
      project.created_at ||= Time.current
      project.save!
    end
  end

  def upsert_curriculum(user, category, item_type, code, title, issuer, started_year, ended_year, description, priority)
    item = ImportedCurriculumItem.find_or_initialize_by(user_id: user.id, credential_code: code)
    item.assign_attributes(
      journey_category_id: category.id,
      curriculum_item_type_id: item_type.id,
      title: title,
      issuer: issuer,
      description: description,
      visibility: 2,
      priority: [priority, 0].max,
      started_on: started_year&.positive? ? Date.new(started_year, 1, 1) : nil,
      ended_on: ended_year&.positive? ? Date.new(ended_year, 12, 31) : nil,
      credential_url: "http://lattes.cnpq.br/#{LATTES_ID}",
      updated_at: Time.current
    )
    item.created_at ||= Time.current
    item.save!
  end
end
