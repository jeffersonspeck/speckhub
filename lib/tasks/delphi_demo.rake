namespace :delphi do
  DEMO_TITLE = "[DEMO] Avaliação de competências digitais na formação de professores".freeze

  desc "Cria um estudo Delphi de demonstração completo (participantes, 3 rodadas, convergência, resultados públicos)"
  task seed_demo: :environment do
    owner = User.find_by(email: "speckaum@gmail.com") || User.where(active: true).order(:id).first
    raise "Nenhum usuário ativo encontrado para ser dono do estudo de demonstração." unless owner

    registered_user = User.where(active: true).where.not(id: owner.id).order(:id).first

    previous_delivery_setting = ActionMailer::Base.perform_deliveries
    ActionMailer::Base.perform_deliveries = false

    research_project = nil

    begin
      ActiveRecord::Base.transaction do
        ResearchProject.where(title: DEMO_TITLE).find_each(&:destroy!)

        research_project = owner.research_projects.create!(
          title: DEMO_TITLE,
          summary: "Projeto de demonstração gerado automaticamente para apresentar o módulo de Técnica Delphi: participantes, rodadas, convergência de respostas e resultados públicos.",
          status: :researching,
          research_type: "Dissertação de mestrado (demonstração)"
        )

        study = research_project.delphi_studies.create!(
          title: "[DEMO] Consenso sobre competências digitais docentes",
          objective: "Identificar, pelo consenso de um painel de especialistas, quais competências digitais são indispensáveis na formação inicial de professores.",
          description: "Estudo de demonstração com dados simulados, usado para apresentar o funcionamento do módulo de Técnica Delphi: convite de participantes, rodadas sucessivas com feedback controlado e consolidação dos resultados.",
          variant: :modified,
          consensus_threshold: 70,
          scale_min: 1,
          scale_max: 5,
          max_rounds: 3,
          stopping_criteria: "Consenso de pelo menos 70% das respostas em torno da mediana, ou no máximo 3 rodadas."
        )

        participants_data = [
          ["Dra. Ana Beatriz Lima", "ana.lima@example.com"],
          ["Prof. Carlos Eduardo Souza", "carlos.souza@example.com"],
          ["Dra. Fernanda Melo", "fernanda.melo@example.com"],
          ["Prof. Ricardo Alves", "ricardo.alves@example.com"],
          ["Dra. Juliana Pereira", "juliana.pereira@example.com"],
          ["Prof. Marcos Vinícius Rocha", "marcos.rocha@example.com"],
          ["Dra. Patrícia Gomes", "patricia.gomes@example.com"]
        ]

        participants = participants_data.map do |name, email|
          study.delphi_participants.create!(name: name, email: email)
        end
        p1, p2, p3, p4, p5, p6, p7 = participants

        if registered_user
          p1.update!(user: registered_user)
          p1.reload
        end

        statement1 = nil
        statement2 = nil
        statement3 = nil
        statement4 = nil
        statement5 = nil

        # Rodada 1 -----------------------------------------------------------
        round1 = study.delphi_rounds.create!(instructions: "Avalie cada proposição de 1 (discordo totalmente) a 5 (concordo totalmente) e, se quiser, justifique sua nota.")
        statement1 = round1.delphi_statements.create!(position: 1, body: "Professores em formação inicial devem dominar o uso pedagógico de ferramentas de Inteligência Artificial generativa.")
        statement2 = round1.delphi_statements.create!(position: 2, body: "A curadoria de recursos educacionais digitais deve ser conteúdo obrigatório na formação inicial docente.")
        statement3 = round1.delphi_statements.create!(position: 3, body: "Noções de segurança e privacidade de dados de estudantes devem ser exigidas na formação docente.")
        statement4 = round1.delphi_statements.create!(position: 4, body: "A criação de conteúdos multimídia (vídeo, podcast) deve ser competência obrigatória do professor recém-formado.")
        statement5 = round1.delphi_statements.create!(position: 5, body: "O letramento em análise de dados educacionais (learning analytics) deve ser obrigatório na formação inicial.")
        round1.open!

        {
          statement1 => { p1 => 5, p2 => 4, p3 => 5, p4 => 4, p5 => 5, p6 => 4, p7 => 5 },
          statement2 => { p1 => 4, p2 => 3, p3 => 4, p4 => 3, p5 => 5, p6 => 4, p7 => 3 },
          statement3 => { p1 => 5, p2 => 5, p3 => 4, p4 => 5, p5 => 4, p6 => 5, p7 => 5 },
          statement4 => { p1 => 2, p2 => 5, p3 => 1, p4 => 4, p5 => 2, p6 => 5, p7 => 3 },
          statement5 => { p1 => 3, p2 => 2, p3 => 4, p4 => 2, p5 => 3, p6 => 1, p7 => 4 }
        }.each do |statement, scores|
          scores.each do |participant, score|
            comment = nil
            comment = "Concordo plenamente, é urgente na formação docente." if statement == statement1 && participant == p1
            comment = "Discordo que deva ser obrigatório — depende do contexto escolar." if statement == statement4 && participant == p3
            DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: score, comment: comment)
          end
          participant_ids = scores.keys.map(&:id)
          study.delphi_participants.where(id: participant_ids, status: :invited).update_all(status: DelphiParticipant.statuses[:active], last_responded_at: Time.current)
        end
        round1.close!

        # Patrícia Gomes participa apenas da primeira rodada e depois sai do painel.
        p7.update!(status: :declined)

        # Rodada 2 -------------------------------------------------------------
        round2 = study.delphi_rounds.create!(instructions: "Veja como o grupo respondeu na rodada anterior e reavalie seu julgamento, se achar necessário.")
        round1.delphi_statements.where(consensus_reached: false).ordered.each_with_index do |statement, index|
          round2.delphi_statements.create!(body: statement.body, position: index + 1, origin: :seed, previous_statement: statement)
        end
        round2.open!

        round2_statement4 = round2.delphi_statements.find_by(previous_statement: statement4)
        round2_statement5 = round2.delphi_statements.find_by(previous_statement: statement5)

        if round2_statement4
          { p1 => 4, p2 => 4, p3 => 3, p4 => 4, p5 => 4, p6 => 4 }.each do |participant, score|
            DelphiResponse.create!(delphi_statement: round2_statement4, delphi_participant: participant, score: score)
          end
        end
        if round2_statement5
          { p1 => 3, p2 => 5, p3 => 2, p4 => 4, p5 => 3, p6 => 5 }.each do |participant, score|
            comment = participant == p6 ? "Ainda tenho dúvidas sobre a viabilidade prática na rede pública." : nil
            DelphiResponse.create!(delphi_statement: round2_statement5, delphi_participant: participant, score: score, comment: comment)
          end
        end
        study.delphi_participants.where(id: [p1, p2, p3, p4, p5, p6].map(&:id)).update_all(last_responded_at: Time.current)
        round2.close!

        # Rodada 3 (apenas se ainda restar proposição sem consenso) -------------
        pending_statement = round2.delphi_statements.find_by(consensus_reached: false)
        if pending_statement
          round3 = study.delphi_rounds.create!(instructions: "Última rodada: busque convergir seu julgamento com o do grupo, se possível.")
          round3_statement = round3.delphi_statements.create!(body: pending_statement.body, position: 1, origin: :seed, previous_statement: pending_statement)
          round3.open!
          { p1 => 3, p2 => 3, p3 => 4, p4 => 3, p5 => 3, p6 => 3 }.each do |participant, score|
            DelphiResponse.create!(delphi_statement: round3_statement, delphi_participant: participant, score: score)
          end
          study.delphi_participants.where(id: [p1, p2, p3, p4, p5, p6].map(&:id)).update_all(last_responded_at: Time.current)
          round3.close!
        end

        study.update!(status: :completed, results_public: true)

        puts "Projeto de demonstração criado: #{research_project.title} (id #{research_project.id})"
        puts "Estudo Delphi: #{study.title} (id #{study.id})"
        puts "Dono: #{owner.email}"
        puts "Link privado (dono): /research_projects/#{research_project.id}/delphi_studies/#{study.id}"
        puts "Link público de resultados: /delphi/resultados/#{study.public_token}"
      end
    ensure
      ActionMailer::Base.perform_deliveries = previous_delivery_setting
    end
  end

  desc "Remove o estudo Delphi de demonstração criado por delphi:seed_demo"
  task remove_demo: :environment do
    removed = ResearchProject.where(title: DEMO_TITLE).destroy_all
    puts "#{removed.size} projeto(s) de demonstração removido(s)."
  end
end
