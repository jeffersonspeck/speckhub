require "nokogiri"

module Lattes
  # Turns the raw Lattes sections into a flat list of entries the curation screen can show.
  # Every entry carries a stable key (so decisions survive a re-read) and a suggested destination.
  class Parser
    SECTIONS = %w[education complementary experience projects productions boards supervisions events awards].freeze

    DEGREE_TAGS = {
      "GRADUACAO" => "Graduação",
      "ESPECIALIZACAO" => "Especialização",
      "MESTRADO" => "Mestrado",
      "MESTRADO-PROFISSIONALIZANTE" => "Mestrado profissional",
      "DOUTORADO" => "Doutorado",
      "POS-DOUTORADO" => "Pós-doutorado",
      "LIVRE-DOCENCIA" => "Livre-docência",
      "CURSO-TECNICO-PROFISSIONALIZANTE" => "Curso técnico",
      "ENSINO-MEDIO-SEGUNDO-GRAU" => "Ensino médio"
    }.freeze

    COMPLEMENTARY_TAGS = {
      "FORMACAO-COMPLEMENTAR-CURSO-DE-CURTA-DURACAO" => "Curso de curta duração",
      "FORMACAO-COMPLEMENTAR-DE-EXTENSAO-UNIVERSITARIA" => "Extensão universitária",
      "MBA" => "MBA",
      "OUTROS" => "Formação complementar"
    }.freeze

    PROJECT_NATURE = {
      "PESQUISA" => "Projeto de pesquisa",
      "EXTENSAO" => "Projeto de extensão",
      "DESENVOLVIMENTO" => "Projeto de desenvolvimento",
      "ENSINO" => "Projeto de ensino",
      "OUTRA" => "Outro projeto"
    }.freeze

    DEFAULT_DESTINATION = {
      "education" => "curriculum:education",
      "complementary" => "curriculum:course",
      "experience" => "curriculum:experience",
      "projects" => "research_project",
      "productions" => "research_project",
      "boards" => "curriculum:examining_board",
      "supervisions" => "curriculum:supervision",
      "events" => "curriculum:event",
      "awards" => "curriculum:award"
    }.freeze

    def initialize(data)
      @data = data.to_h.with_indifferent_access
    end

    def profile
      doc = cv_document
      general = doc["DADOS-GERAIS"] || {}
      {
        "name" => general["NOME-COMPLETO"],
        "updated_on" => parse_ddmmyyyy(doc["DATA-ATUALIZACAO"])&.iso8601
      }
    end

    def entries
      list = education + complementary + experience + projects + productions + boards + supervisions + events + awards
      list.each { |entry| entry["suggested_destination"] ||= DEFAULT_DESTINATION.fetch(entry["section"]) }
      list.reject { |entry| entry["title"].blank? }.uniq { |entry| entry["key"] }
    end

    private

    def cv_document
      raw = @data.dig(:estrutura, "cvdoc")
      raw.is_a?(String) ? JSON.parse(raw) : raw.to_h
    rescue JSON::ParserError
      {}
    end

    # --- Formação acadêmica -------------------------------------------------

    def education
      xml_nodes(:formacao, DEGREE_TAGS.keys.map { |tag| "//FORMACAO-ACADEMICA-TITULACAO/#{tag}" }.join(" | ")).map do |node|
        kind = DEGREE_TAGS.fetch(node.name, node.name.titleize)
        course = node["NOME-CURSO"].presence || kind
        advisor = node["NOME-COMPLETO-DO-ORIENTADOR"].presence || node["NOME-DO-ORIENTADOR"].presence
        thesis = node["TITULO-DA-DISSERTACAO-TESE"].presence || node["TITULO-DO-TRABALHO-DE-CONCLUSAO-DE-CURSO"].presence ||
                 node["TITULO-DO-TRABALHO-DE-CONCLUSAO"].presence || node["TITULO-DA-MONOGRAFIA"].presence
        thesis = nil if thesis.to_s.match?(/\An[aã]o obrigat/i)
        members = []
        members << member(advisor, "advisor") if advisor
        members << member(node["NOME-DO-CO-ORIENTADOR"], "co_advisor") if node["NOME-DO-CO-ORIENTADOR"].present?

        entry(
          key: "education-#{node.name.downcase}-#{node["SEQUENCIA-FORMACAO"]}",
          section: "education",
          kind:,
          title: course == kind || course.match?(/\A(#{Regexp.escape(kind)}|MBA)\b/i) ? course : "#{kind} em #{course}",
          institution: node["NOME-INSTITUICAO"],
          started_on: year_date(node["ANO-DE-INICIO"]),
          ended_on: year_date(node["ANO-DE-CONCLUSAO"], last_day: true),
          description: [thesis && "Trabalho: #{thesis}", status_label(node["STATUS-DO-CURSO"])].compact.join("\n").presence,
          members:
        )
      end
    end

    def complementary
      xml_nodes(:formacao, COMPLEMENTARY_TAGS.keys.map { |tag| "//FORMACAO-COMPLEMENTAR/#{tag}" }.join(" | ")).map do |node|
        hours = node["CARGA-HORARIA"].presence
        entry(
          key: "complementary-#{node["SEQUENCIA-FORMACAO"]}",
          section: "complementary",
          kind: COMPLEMENTARY_TAGS.fetch(node.name, "Formação complementar"),
          title: node["NOME-CURSO"],
          institution: node["NOME-INSTITUICAO"],
          started_on: year_date(node["ANO-DE-INICIO"]),
          ended_on: year_date(node["ANO-DE-CONCLUSAO"], last_day: true),
          description: hours && "Carga horária: #{hours}h"
        )
      end
    end

    # --- Atuação profissional e projetos -------------------------------------

    def experience
      xml_nodes(:atuacoes, "//ATUACAO-PROFISSIONAL/VINCULOS").each_with_index.map do |node, index|
        institution = node.parent["NOME-INSTITUICAO"]
        role = [node["OUTRO-ENQUADRAMENTO-FUNCIONAL-INFORMADO"], node["OUTRO-VINCULO-INFORMADO"]].map(&:presence).compact.first ||
               node["ENQUADRAMENTO-FUNCIONAL"].to_s.tr("_", " ").capitalize.presence || "Vínculo"
        entry(
          key: "experience-#{node.parent["SEQUENCIA-ATIVIDADE"]}-#{node["SEQUENCIA-HISTORICO"].presence || index}",
          section: "experience",
          kind: "Atuação profissional",
          title: [role, institution].compact.join(" — "),
          institution:,
          started_on: year_date(node["ANO-INICIO"], node["MES-INICIO"]),
          ended_on: year_date(node["ANO-FIM"], node["MES-FIM"], last_day: true),
          description: node["OUTRAS-INFORMACOES"]
        )
      end
    end

    def projects
      xml_nodes(:atuacoes, "//PROJETO-DE-PESQUISA").map do |node|
        institution = node.ancestors("ATUACAO-PROFISSIONAL").first&.[]("NOME-INSTITUICAO")
        team = node.xpath(".//INTEGRANTES-DO-PROJETO").map do |person|
          member(person["NOME-COMPLETO"], person["FLAG-RESPONSAVEL"] == "SIM" ? "Coordenador(a)" : "Integrante")
        end
        finished = node["SITUACAO"] == "CONCLUIDO"
        entry(
          key: "project-#{node["SEQUENCIA-PROJETO"]}-#{node["NOME-DO-PROJETO"].to_s.parameterize.first(40)}",
          section: "projects",
          kind: PROJECT_NATURE.fetch(node["NATUREZA"].to_s, "Projeto"),
          title: node["NOME-DO-PROJETO"],
          institution:,
          started_on: year_date(node["ANO-INICIO"]),
          ended_on: year_date(node["ANO-FIM"], last_day: true),
          description: node["DESCRICAO-DO-PROJETO"],
          members: team,
          authors: team.map { |person| person["name"] }.join("; ").presence,
          research_status: finished ? "archived" : "researching"
        )
      end
    end

    # --- Produções, bancas, orientações e eventos ---------------------------

    def productions
      Array(@data[:producoes]).map do |item|
        homepage = item.dig("complementos", "homepage").presence
        link = item["urlProducao"].to_s.delete("[]").presence
        doi = link if link.to_s.match?(%r{\A10\.\d{4,}/})
        venue_event = item["nomeEvento"].presence
        venue_journal = item["nmePeriodico"].presence || item["tituloPeriodicoPublic"].presence
        entry(
          key: "production-#{item["seqProducao"]}",
          section: "productions",
          kind: [item["subTipoproducao"], item["producaoNomeTipoExibicao"].presence || item["producaoNomeTipo"]].compact.uniq.join(" · "),
          title: item["tituloProducao"],
          institution: venue_journal || venue_event,
          started_on: year_date(item["anoProducao"]),
          ended_on: year_date(item["anoProducao"], last_day: true),
          description: item.dig("complementos", "informacoesAdicionais"),
          url: homepage || (link unless doi),
          doi:,
          authors: coauthors(item),
          journal: venue_journal,
          event_name: venue_event,
          citation: item["referenciaFormatada"].presence || item["tituloDosAnaisOuProcedings"].presence,
          research_type: item["subTipoproducao"],
          research_status: "published"
        )
      end
    end

    def boards
      Array(@data[:bancas]).map do |item|
        candidates = item["nomeOrientado"].to_s.split(/;| e /).map(&:strip).compact_blank
        members = candidates.map { |name| member(name, "student") } +
                  Array(item["coautores"]).map { |person| member(person["nomeCitacaoBibliografica"], "board_member") }
        entry(
          key: "board-#{item["seqProducao"]}",
          section: "boards",
          kind: [item["tipoBanca"], item["tipoProducao"]].compact.join(" · "),
          title: item["tituloProducao"],
          institution: item["nomeInstituicaoTese"],
          started_on: year_date(item["anoProducao"]),
          ended_on: year_date(item["anoProducao"], last_day: true),
          description: [item["curso"].presence && "Curso: #{item["curso"]}", candidates.any? ? "Candidato(s): #{candidates.join(', ')}" : nil].compact.join("\n").presence,
          members:
        )
      end
    end

    def supervisions
      Array(@data[:orientacoes]).map do |item|
        students = item["nomeOrientado"].to_s.split(/;| e /).map(&:strip).compact_blank
        entry(
          key: "supervision-#{item["seqProducao"]}",
          section: "supervisions",
          kind: [item["tipoProducao"], item["tipoOrientacao"]].compact_blank.join(" · "),
          title: item["tituloProducao"],
          institution: item["nomeInstituicaoTese"],
          started_on: year_date(item["anoProducao"]),
          ended_on: year_date(item["anoProducao"], last_day: true),
          description: [item["curso"].presence && "Curso: #{item["curso"]}", students.any? ? "Orientando(s): #{students.join(', ')}" : nil].compact.join("\n").presence,
          members: students.map { |name| member(name, "student") }
        )
      end
    end

    def events
      Array(@data[:eventos]).map do |item|
        place = [item["localEvento"], item["cidadeEvento"]].compact_blank.join(", ")
        entry(
          key: "event-#{item["seqProducao"]}",
          section: "events",
          kind: [item["tipoEvento"], item["tipoProducao"]].compact_blank.join(" · "),
          title: item["tituloProducao"].presence || item["nomeEvento"],
          institution: item["instituicaoPromotora"],
          started_on: year_date(item["anoProducao"]),
          ended_on: year_date(item["anoProducao"], last_day: true),
          description: [item.dig("complementos", "informacoesAdicionais"), place.presence && "Local: #{place}"].compact_blank.join("\n").presence,
          url: item.dig("complementos", "homepage")
        )
      end
    end

    def awards
      xml_nodes(:premios, "//PREMIO-TITULO").each_with_index.map do |node, index|
        entry(
          key: "award-#{node["ANO-DA-PREMIACAO"]}-#{index}",
          section: "awards",
          kind: "Prêmio ou título",
          title: node["NOME-DO-PREMIO-OU-TITULO"],
          institution: node["NOME-DA-ENTIDADE-PROMOTORA"],
          started_on: year_date(node["ANO-DA-PREMIACAO"]),
          ended_on: year_date(node["ANO-DA-PREMIACAO"], last_day: true)
        )
      end
    end

    # --- Helpers -------------------------------------------------------------

    def entry(**attributes)
      attributes.transform_keys(&:to_s).transform_values { |value| value.is_a?(String) ? clean(value) : value }.compact
    end

    def member(name, role)
      { "name" => clean(name.to_s).first(160), "role" => role }
    end

    def coauthors(item)
      Array(item["coautores"]).map { |person| person["nomeCitacaoBibliografica"] }.compact_blank.join("; ").presence
    end

    def xml_nodes(key, xpath)
      text = @data[key]
      return [] if text.blank?

      Nokogiri::XML(text).xpath(xpath)
    end

    def year_date(year, month = nil, last_day: false)
      year = year.to_i
      return nil unless year.between?(1900, 2100)

      month = month.to_i.between?(1, 12) ? month.to_i : (last_day ? 12 : 1)
      date = Date.new(year, month, 1)
      (last_day ? date.end_of_month : date).iso8601
    end

    def parse_ddmmyyyy(value)
      Date.strptime(value.to_s, "%d%m%Y")
    rescue Date::Error
      nil
    end

    def status_label(status)
      { "CONCLUIDO" => "Concluído", "EM_ANDAMENTO" => "Em andamento", "INCOMPLETO" => "Incompleto" }[status.to_s]
    end

    def clean(text)
      CGI.unescapeHTML(text.to_s).gsub(/[^\S\n]+/, " ").gsub(/ *\n */, "\n").strip
    end
  end
end
