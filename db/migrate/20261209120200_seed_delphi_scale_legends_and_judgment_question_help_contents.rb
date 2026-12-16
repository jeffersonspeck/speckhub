class SeedDelphiScaleLegendsAndJudgmentQuestionHelpContents < ActiveRecord::Migration[8.1]
  CONTENT = {
    "delphi_study_scale_legends" => {
      "pt-BR" => { title: "Legendas da escala", body: "Dê um rótulo a cada valor da escala para orientar os participantes — por exemplo, 1 = \"Discordo totalmente\" e 5 = \"Concordo totalmente\". Os campos mudam conforme o mínimo e o máximo definidos acima. Campo opcional: deixe em branco para mostrar apenas o número." },
      "en" => { title: "Scale legends", body: "Give each scale value a label to guide participants — e.g. 1 = \"Strongly disagree\" and 5 = \"Strongly agree\". The fields change as you adjust the minimum and maximum above. Optional: leave blank to show only the number." }
    },
    "delphi_round_judgment_question" => {
      "pt-BR" => { title: "Pergunta de julgamento da rodada", body: "Substitui, só nesta rodada, a pergunta padrão \"Qual é o seu julgamento sobre esta proposição?\". A escala continua sendo sempre de concordância — use este campo para dizer com o quê exatamente o participante deve concordar ou discordar. Campo opcional." },
      "en" => { title: "Round judgment question", body: "Replaces, for this round only, the default question \"What is your judgment on this statement?\". The scale is still always an agreement scale — use this field to say exactly what the participant should agree or disagree with. Optional." }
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
