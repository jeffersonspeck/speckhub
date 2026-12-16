class SeedDelphiConsentTermsHelpContent < ActiveRecord::Migration[8.1]
  CONTENT = {
    "delphi_study_consent_terms" => {
      "pt-BR" => { title: "Texto de aceite para participantes", body: "Texto mostrado ao especialista antes de ele responder pela primeira vez, pedindo que aceite participar e descreva sua formação. Vem pré-preenchido com um texto padrão de consentimento livre e esclarecido — edite como quiser para esta técnica." },
      "en" => { title: "Participant acceptance text", body: "Text shown to the expert before they respond for the first time, asking them to accept participation and describe their background. Comes pre-filled with a standard informed-consent text — edit it however you like for this study." }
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
