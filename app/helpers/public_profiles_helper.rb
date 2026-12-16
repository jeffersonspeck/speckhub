module PublicProfilesHelper
  PORTUGUESE_WORDS = %w[de da do das dos e em na no nas nos para com uma um os as que por sobre ensino educacao uso estudo].freeze
  ENGLISH_WORDS = %w[the of and in on for with a an to from towards using use study education what is are].freeze

  # Dates saved for a whole year (1 Jan to 31 Dec) show only the year; with no end, or an end
  # still ahead, the item is ongoing.
  def public_profile_period(item)
    from = item.started_on
    to = item.ended_on
    return unless from || to
    return t("journey.public_profile.ongoing") if to.nil? || to > Date.current

    first = from&.year
    last = public_profile_date(to)
    first && first != to.year ? "#{first}–#{last}" : last
  end

  def public_profile_date(date)
    return date.year.to_s if (date.month == 12 && date.day == 31) || (date.month == 1 && date.day == 1)

    l(date, format: "%m/%Y")
  end

  # PT or EN, guessed from the words of a title; nil when it is not clear.
  def public_profile_language(text)
    words = I18n.transliterate(text.to_s).downcase.scan(/[a-z]+/)
    portuguese = words.count { |word| word.in?(PORTUGUESE_WORDS) }
    english = words.count { |word| word.in?(ENGLISH_WORDS) }
    return if portuguese == english

    portuguese > english ? "PT" : "EN"
  end

  # Where the proof of a résumé item is: its public certificate, or a link that is about the item
  # itself. The general address of the CV (the whole Lattes page) is not a proof of anything.
  def public_profile_proof_url(item)
    return rails_blob_path(item.document, disposition: "inline") if item.public_document?
    return if item.credential_url.blank? || PublicProfiles::ExternalLinks.profile_address?(item.credential_url)

    item.credential_url
  end

  # Category names such as "Prêmios e reconhecimentos" become "Prêmios" on the tabs.
  def public_profile_tab_name(name)
    name.to_s.split(/\s+(?:e|and|&)\s+/i).first.presence || name.to_s
  end

  # The biography with plain web addresses turned into links that open in a new tab.
  def public_profile_bio(bio)
    fragment = Nokogiri::HTML::DocumentFragment.parse(rich_text_content(bio))
    fragment.xpath(".//text()[not(ancestor::a)]").each do |node|
      next unless node.text.match?(PublicProfiles::ExternalLinks::URL)

      html = ERB::Util.html_escape(node.text).to_str.gsub(PublicProfiles::ExternalLinks::URL) do |match|
        url = match.sub(/[.,;:)]+\z/, "")
        rest = match.delete_prefix(url)
        %(<a href="#{url}" target="_blank" rel="noopener noreferrer">#{url}</a>#{rest})
      end
      node.replace(Nokogiri::HTML::DocumentFragment.parse(html))
    end
    fragment.to_html.html_safe
  end

  # Visitors and other members can report a profile; its owner cannot.
  def public_profile_reportable?
    !(user_signed_in? && current_user == @user) && @profile.persisted?
  end

  def public_profile_report_path
    new_content_report_path(reportable_type: "JourneyProfile", reportable_id: @profile.id, reported_url: request.original_url)
  end

  # Authors of a research in the order they were registered, the profile owner in bold.
  # The owner is recognized by account or by name ("Speck, Jefferson Rodrigo" = "Jefferson Rodrigo Speck").
  def public_profile_authors(project, owner)
    authors = project.research_contributors.reject(&:declined?).sort_by { |author| [author.position.to_i, author.name.to_s, author.id.to_i] }
    return if authors.empty?

    owner_name = public_profile_name_key(owner&.name)
    names = authors.map do |author|
      owner_match = (owner && author.user_id == owner.id) || (owner_name.present? && public_profile_name_key(author.name) == owner_name)
      owner_match ? tag.strong(author.name) : author.name
    end
    safe_join(names, "; ")
  end

  def public_profile_name_key(name)
    I18n.transliterate(name.to_s).downcase.scan(/[a-z]+/).sort
  end
end
