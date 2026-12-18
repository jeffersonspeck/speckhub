require "json"
require "net/http"

module Lattes
  # Reads a public CV from the CNPq search API, the same one busca-cv-lattes.cnpq.br uses.
  # Each section is a separate request; one that fails is reported and the rest still come.
  class Client
    class Error < StandardError; end

    BASE_URL = "https://busca-cv-lattes-api.cnpq.br/busca-textual-api/v1/busca-curriculo/cv/".freeze
    LATTES_ID = /\b(\d{16})\b/
    XML_SECTIONS = { formacao: "formacao", atuacoes: "atuacoes", premios: "premios-titulos" }.freeze
    JSON_SECTIONS = { bancas: "bancas", eventos: "eventos", orientacoes: "orientacoes" }.freeze
    TIMEOUT = 20

    Response = Data.define(:lattes_id, :data, :failed_sections)

    # Accepts the 16-digit id alone or any Lattes link that carries it.
    def self.extract_id(value)
      value.to_s[LATTES_ID, 1]
    end

    def initialize(lattes_id)
      @lattes_id = self.class.extract_id(lattes_id) || raise(Error, I18n.t("lattes_import.errors.invalid_id"))
    end

    def fetch
      failed = []
      data = { estrutura: get_json("estrutura") }
      raise Error, I18n.t("lattes_import.errors.not_found") unless data[:estrutura].is_a?(Hash)

      XML_SECTIONS.each do |key, section|
        data[key] = attempt(failed, key) { get_text("secao.xml?secao=#{section}") }
      end
      JSON_SECTIONS.each do |key, path|
        data[key] = attempt(failed, key) { get_json("#{path}?idiomaAplicacao=1") }
      end
      data[:producoes] = attempt(failed, :producoes) { productions }

      Response.new(lattes_id: @lattes_id, data:, failed_sections: failed)
    rescue Error
      raise
    rescue StandardError => error
      raise Error, I18n.t("lattes_import.errors.unavailable", message: error.message)
    end

    private

    def attempt(failed, key)
      yield
    rescue StandardError => error
      Rails.logger.warn("[Lattes] #{@lattes_id} #{key}: #{error.class} #{error.message}")
      failed << key.to_s
      nil
    end

    def productions
      sequences = Array(get_json("producao/sequencias")&.dig("seqs"))
      return [] if sequences.empty?

      get_json("producao/por-sequencias?idiomaAplicacao=1", body: sequences)
    end

    def get_json(path, body: nil)
      text = get_text(path, body:)
      text.blank? ? nil : JSON.parse(text)
    end

    def get_text(path, body: nil)
      uri = URI.join(BASE_URL, "#{@lattes_id}/#{path}")
      request = body ? Net::HTTP::Post.new(uri) : Net::HTTP::Get.new(uri)
      request["Accept"] = "application/json, application/xml, text/xml, */*"
      request["Accept-Language"] = "pt-BR"
      request["User-Agent"] = "SpeckHub-LattesImport/1.0"
      if body
        request["Content-Type"] = "application/json"
        request.body = JSON.generate(body)
      end

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: TIMEOUT, read_timeout: TIMEOUT) do |http|
        http.request(request)
      end
      raise Error, I18n.t("lattes_import.errors.not_found") if response.code == "404"
      raise Error, "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      utf8(response.body.to_s)
    end

    def utf8(text)
      text = text.dup.force_encoding(Encoding::UTF_8)
      text.valid_encoding? ? text : text.force_encoding(Encoding::ISO_8859_1).encode(Encoding::UTF_8)
    end
  end
end
