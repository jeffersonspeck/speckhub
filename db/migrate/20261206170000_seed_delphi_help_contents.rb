class SeedDelphiHelpContents < ActiveRecord::Migration[8.1]
  CONTENT = {
    "delphi_study_title" => {
      "pt-BR" => { title: "Título do estudo", body: "Título breve do estudo Delphi. Fica visível para você e, se os resultados forem tornados públicos, para quem acessar o link público. Ex.: \"Consenso sobre competências digitais docentes\"." },
      "en" => { title: "Study title", body: "Short title for the Delphi study. Visible to you and, if results are made public, to anyone who opens the public link. E.g.: \"Consensus on digital competencies for teacher education\"." }
    },
    "delphi_study_objective" => {
      "pt-BR" => { title: "Objetivo do estudo", body: "O que o painel de especialistas deve ajudar a esclarecer ou decidir. Aparece no topo da página do estudo e, se os resultados forem públicos, também na página pública — ajuda participantes e leitores a entenderem o propósito da consulta." },
      "en" => { title: "Study objective", body: "What the expert panel should help clarify or decide. Shown at the top of the study page and, if results are public, on the public results page too — it helps participants and readers understand the purpose of the consultation." }
    },
    "delphi_study_description" => {
      "pt-BR" => { title: "Descrição do estudo", body: "Contexto mais detalhado sobre o estudo: motivação, escopo, critérios de seleção dos especialistas etc. Fica visível apenas para você, na página privada do estudo — não aparece na página pública de resultados." },
      "en" => { title: "Study description", body: "More detailed context about the study: motivation, scope, criteria used to select experts, etc. Only visible to you, on the private study page — it never appears on the public results page." }
    },
    "delphi_study_variant" => {
      "pt-BR" => { title: "Variante da técnica", body: "Define como as proposições são geradas e como o consenso é buscado. Use o botão \"Variantes da técnica\", na seção de fundamentação, para ver a explicação de cada variante com as referências na literatura." },
      "en" => { title: "Technique variant", body: "Determines how statements are generated and how consensus is pursued. Use the \"Technique variants\" button in the rationale section to see each variant explained, with its sources." }
    },
    "delphi_study_max_rounds" => {
      "pt-BR" => { title: "Máximo de rodadas", body: "Número máximo de rodadas antes de encerrar o estudo, mesmo que o consenso não tenha sido alcançado em todas as proposições. Deixe em branco para não limitar." },
      "en" => { title: "Maximum rounds", body: "Maximum number of rounds before ending the study, even if consensus has not been reached on every statement. Leave blank for no limit." }
    },
    "delphi_study_scale_min" => {
      "pt-BR" => { title: "Valor mínimo da escala", body: "Menor valor da escala numérica que os participantes usarão para avaliar cada proposição — por exemplo, 1 para \"discordo totalmente\"." },
      "en" => { title: "Scale minimum", body: "Lowest value of the numeric scale participants will use to rate each statement — e.g. 1 for \"strongly disagree\"." }
    },
    "delphi_study_scale_max" => {
      "pt-BR" => { title: "Valor máximo da escala", body: "Maior valor da escala numérica que os participantes usarão para avaliar cada proposição — por exemplo, 5 para \"concordo totalmente\"." },
      "en" => { title: "Scale maximum", body: "Highest value of the numeric scale participants will use to rate each statement — e.g. 5 for \"strongly agree\"." }
    },
    "delphi_study_consensus_threshold" => {
      "pt-BR" => { title: "Limite de consenso", body: "Percentual mínimo de respostas que precisam estar próximas da mediana (±1 ponto) para uma proposição ser considerada consensual. A literatura costuma usar entre 51% e 80%; 70% é um critério comum." },
      "en" => { title: "Consensus threshold", body: "Minimum percentage of answers that must fall close to the median (±1 point) for a statement to be considered consensual. The literature commonly uses values between 51% and 80%; 70% is a frequent choice." }
    },
    "delphi_study_stopping_criteria" => {
      "pt-BR" => { title: "Critério de parada", body: "Anotação para seu próprio controle sobre a regra usada para decidir quando parar de abrir novas rodadas — por exemplo, consenso mínimo atingido, estabilidade das respostas entre rodadas, ou o número máximo de rodadas definido acima." },
      "en" => { title: "Stopping criteria", body: "A note for your own reference describing the rule you will use to decide when to stop opening new rounds — e.g. minimum consensus reached, stability of answers between rounds, or the maximum number of rounds set above." }
    },
    "delphi_participant_registered_user" => {
      "pt-BR" => { title: "Usuário cadastrado", body: "Se o especialista já tem conta neste portal, busque-o aqui para vincular o convite à conta dele — isso preenche automaticamente o nome. Deixe em branco para convidar alguém sem cadastro no portal." },
      "en" => { title: "Registered user", body: "If the expert already has an account on this portal, search for them here to link the invitation to their account — this fills in the name automatically. Leave blank to invite someone without an account." }
    },
    "delphi_participant_name" => {
      "pt-BR" => { title: "Nome do participante", body: "Nome do especialista convidado. Mesmo quando ele não tem cadastro no portal, o nome é sempre registrado — a técnica Delphi é anônima entre os participantes do painel, mas nunca para quem conduz o estudo." },
      "en" => { title: "Participant name", body: "Name of the invited expert. Even when they have no account on the portal, the name is always recorded — the Delphi technique is anonymous among panel participants, but never to whoever runs the study." }
    },
    "delphi_participant_email" => {
      "pt-BR" => { title: "E-mail do participante", body: "E-mail para onde será enviado o link individual de participação. Cada participante acessa e responde pelo seu próprio link, sem ver as respostas dos demais." },
      "en" => { title: "Participant email", body: "Email address where the individual participation link will be sent. Each participant accesses and answers through their own link, without seeing anyone else's answers." }
    },
    "delphi_round_instructions" => {
      "pt-BR" => { title: "Instruções da rodada", body: "Orientações exibidas aos participantes ao abrirem esta rodada — por exemplo, como interpretar as proposições ou como a rodada anterior foi resumida. Campo opcional." },
      "en" => { title: "Round instructions", body: "Guidance shown to participants when they open this round — for example, how to interpret the statements or how the previous round was summarized. Optional." }
    },
    "delphi_statement_body" => {
      "pt-BR" => { title: "Texto da proposição", body: "Texto da proposição a ser avaliada pelo painel nesta rodada. Em rodadas seguintes, proposições sem consenso da rodada anterior são copiadas automaticamente — edite ou complemente conforme necessário." },
      "en" => { title: "Statement text", body: "Text of the statement the panel will rate in this round. In later rounds, statements that did not reach consensus in the previous round are copied over automatically — edit or refine them as needed." }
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
