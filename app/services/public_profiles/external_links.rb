# The buttons of a public profile that lead to other sites: the links the person registered,
# plus Lattes, ORCID and Google Scholar addresses written in the biography as plain text.
module PublicProfiles
  class ExternalLinks
    Link = Struct.new(:url, :label, :icon, keyword_init: true)

    KNOWN = [
      { host: /(\A|\.)lattes\.cnpq\.br\z/, label: "Lattes", icon: "fas fa-graduation-cap", code: "lattes" },
      { host: /(\A|\.)orcid\.org\z/, label: "ORCID", icon: "fab fa-orcid", code: "orcid" },
      { host: /\Ascholar\.google\./, label: "Google Scholar", icon: "fas fa-book-open", code: "google_scholar" }
    ].freeze
    URL = %r{https?://[^\s<>"']+}i

    def initialize(profile_links, bio)
      @profile_links = profile_links
      @bio = bio
    end

    def call
      links = @profile_links.filter_map do |profile_link|
        known = self.class.known(profile_link.url)
        next if profile_link.url.blank?

        Link.new(url: profile_link.url, label: profile_link.label.presence || known&.dig(:label) || profile_link.profile_link_type.name,
                 icon: known&.dig(:icon) || profile_link.profile_link_type.icon_class.presence || "fas fa-link")
      end
      from_bio.each do |url, known|
        next if links.any? { |link| self.class.known(link.url) == known }

        links << Link.new(url: url, label: known[:label], icon: known[:icon])
      end
      links
    end

    # Addresses that identify the person (the Lattes CV, the ORCID record) rather than one item.
    def self.profile_address?(url)
      uri = URI.parse(url.to_s.strip)
      known = known(url)
      return false unless known

      path = uri.path.to_s.delete_suffix("/")
      known[:label] == "Lattes" ? path.match?(%r{\A/\d+\z}) : path.match?(%r{\A/[\d-]+\z}) || known[:label] == "Google Scholar"
    rescue URI::InvalidURIError
      false
    end

    # Lattes, ORCID and Google Scholar addresses written in the biography that are not saved as links,
    # as [url, known] pairs. The profile form offers them as links so they can be kept or removed.
    def self.unsaved_bio_links(profile_links, bio)
      saved = profile_links.map { |link| known(link.url) }.compact
      new(profile_links, bio).send(:from_bio).reject { |_url, known| saved.include?(known) }.uniq { |_url, known| known }
    end

    def self.known(url)
      host = URI.parse(url.to_s.strip).host.to_s.downcase
      KNOWN.find { |entry| host.match?(entry[:host]) }
    rescue URI::InvalidURIError
      nil
    end

    private

    def from_bio
      text = ActionView::Base.full_sanitizer.sanitize(@bio.to_s)
      text.scan(URL).map { |url| url.sub(/[.,;:)]+\z/, "") }.filter_map do |url|
        known = self.class.known(url)
        [url, known] if known
      end.uniq { |_url, known| known }
    end
  end
end
