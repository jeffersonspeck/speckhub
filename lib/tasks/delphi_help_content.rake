namespace :delphi do
  desc "Cria ou atualiza os textos de ajuda (botão 'explicar') de cada campo do módulo Delphi"
  task seed_help_content: :environment do
    entries = {
      "delphi_study_title" => {
        "pt-BR" => ["Título do estudo", "Título breve do estudo Delphi. Fica visível para você e, se os resultados forem tornados públicos, para quem acessar o link público. Ex.: \"Consenso sobre competências digitais docentes\"."],
        "en" => ["Study title", "Short title for the Delphi study. Visible to you and, if results are made public, to anyone who opens the public link. E.g.: \"Consensus on digital competencies for teacher education\"."]
      },
      "delphi_study_objective" => {
        "pt-BR" => ["Objetivo do estudo", "O que o painel de especialistas deve ajudar a esclarecer ou decidir. Aparece no topo da página do estudo e, se os resultados forem públicos, também na página pública — ajuda participantes e leitores a entenderem o propósito da consulta."],
        "en" => ["Study objective", "What the expert panel should help clarify or decide. Shown at the top of the study page and, if results are public, on the public results page too — it helps participants and readers understand the purpose of the consultation."]
      },
      "delphi_study_description" => {
        "pt-BR" => ["Descrição do estudo", "Contexto mais detalhado sobre o estudo: motivação, escopo, critérios de seleção dos especialistas etc. Fica visível apenas para você, na página privada do estudo — não aparece na página pública de resultados."],
        "en" => ["Study description", "More detailed context about the study: motivation, scope, criteria used to select experts, etc. Only visible to you, on the private study page — it never appears on the public results page."]
      },
      "delphi_study_variant" => {
        "pt-BR" => ["Variante da técnica", "Define como as proposições são geradas e como o consenso é buscado. Use o botão \"Variantes da técnica\", na seção de fundamentação, para ver a explicação de cada variante com as referências na literatura."],
        "en" => ["Technique variant", "Determines how statements are generated and how consensus is pursued. Use the \"Technique variants\" button in the rationale section to see each variant explained, with its sources."]
      },
      "delphi_study_max_rounds" => {
        "pt-BR" => ["Máximo de rodadas", "Número máximo de rodadas antes de encerrar o estudo, mesmo que o consenso não tenha sido alcançado em todas as proposições. Deixe em branco para não limitar."],
        "en" => ["Maximum rounds", "Maximum number of rounds before ending the study, even if consensus has not been reached on every statement. Leave blank for no limit."]
      },
      "delphi_study_scale_min" => {
        "pt-BR" => ["Valor mínimo da escala", "Menor valor da escala numérica que os participantes usarão para avaliar cada proposição — por exemplo, 1 para \"discordo totalmente\"."],
        "en" => ["Scale minimum", "Lowest value of the numeric scale participants will use to rate each statement — e.g. 1 for \"strongly disagree\"."]
      },
      "delphi_study_scale_max" => {
        "pt-BR" => ["Valor máximo da escala", "Maior valor da escala numérica que os participantes usarão para avaliar cada proposição — por exemplo, 5 para \"concordo totalmente\"."],
        "en" => ["Scale maximum", "Highest value of the numeric scale participants will use to rate each statement — e.g. 5 for \"strongly agree\"."]
      },
      "delphi_study_consensus_threshold" => {
        "pt-BR" => ["Limite de consenso", "Percentual mínimo de respostas que precisam estar próximas da mediana (±1 ponto) para uma proposição ser considerada consensual. A literatura costuma usar entre 51% e 80%; 70% é um critério comum."],
        "en" => ["Consensus threshold", "Minimum percentage of answers that must fall close to the median (±1 point) for a statement to be considered consensual. The literature commonly uses values between 51% and 80%; 70% is a frequent choice."]
      },
      "delphi_study_stopping_criteria" => {
        "pt-BR" => ["Critério de parada", "Anotação para seu próprio controle sobre a regra usada para decidir quando parar de abrir novas rodadas — por exemplo, consenso mínimo atingido, estabilidade das respostas entre rodadas, ou o número máximo de rodadas definido acima."],
        "en" => ["Stopping criteria", "A note for your own reference describing the rule you will use to decide when to stop opening new rounds — e.g. minimum consensus reached, stability of answers between rounds, or the maximum number of rounds set above."]
      },
      "delphi_participant_registered_user" => {
        "pt-BR" => ["Usuário cadastrado", "Se o especialista já tem conta neste portal, busque-o aqui para vincular o convite à conta dele — isso preenche automaticamente o nome. Deixe em branco para convidar alguém sem cadastro no portal."],
        "en" => ["Registered user", "If the expert already has an account on this portal, search for them here to link the invitation to their account — this fills in the name automatically. Leave blank to invite someone without an account."]
      },
      "delphi_participant_name" => {
        "pt-BR" => ["Nome do participante", "Nome do especialista convidado. Mesmo quando ele não tem cadastro no portal, o nome é sempre registrado — a técnica Delphi é anônima entre os participantes do painel, mas nunca para quem conduz o estudo."],
        "en" => ["Participant name", "Name of the invited expert. Even when they have no account on the portal, the name is always recorded — the Delphi technique is anonymous among panel participants, but never to whoever runs the study."]
      },
      "delphi_participant_email" => {
        "pt-BR" => ["E-mail do participante", "E-mail para onde será enviado o link individual de participação. Cada participante acessa e responde pelo seu próprio link, sem ver as respostas dos demais."],
        "en" => ["Participant email", "Email address where the individual participation link will be sent. Each participant accesses and answers through their own link, without seeing anyone else's answers."]
      },
      "delphi_round_instructions" => {
        "pt-BR" => ["Instruções da rodada", "Orientações exibidas aos participantes ao abrirem esta rodada — por exemplo, como interpretar as proposições ou como a rodada anterior foi resumida. Campo opcional."],
        "en" => ["Round instructions", "Guidance shown to participants when they open this round — for example, how to interpret the statements or how the previous round was summarized. Optional."]
      },
      "delphi_statement_body" => {
        "pt-BR" => ["Texto da proposição", "Texto da proposição a ser avaliada pelo painel nesta rodada. Em rodadas seguintes, proposições sem consenso da rodada anterior são copiadas automaticamente — edite ou complemente conforme necessário."],
        "en" => ["Statement text", "Text of the statement the panel will rate in this round. In later rounds, statements that did not reach consensus in the previous round are copied over automatically — edit or refine them as needed."]
      }
    }

    created = 0
    updated = 0

    entries.each do |key, by_locale|
      by_locale.each do |locale, (title, body)|
        help_content = HelpContent.find_or_initialize_by(key: key, locale: locale)
        help_content.title = title
        help_content.body = body
        help_content.published = true
        if help_content.new_record?
          help_content.save!
          created += 1
        elsif help_content.changed? || help_content.body.to_plain_text != body
          help_content.save!
          updated += 1
        end
      end
    end

    puts "Textos de ajuda do Delphi: #{created} criado(s), #{updated} atualizado(s)."
  end
end
