# Recognizes when separately registered radar items are the same event or journal and ties
# them together through a shared identity_key. This is internal: nobody is told about the
# other registrations, it only avoids offering someone what they already have.
#
# Two items are the same when kind and year match and, of acronym and address, at least one
# is equal and none that both have filled in differs. Calls are told apart by acronym or
# name within the same event or journal; their address is ignored, as it is often the one
# of the main page.
module RadarIdentity
  extend ActiveSupport::Concern

  IDENTITY_FIELDS = %w[kind identity_year acronym_key url_key parent_id].freeze
  YEAR = /(?<!\d)(?:19|20)\d{2}(?!\d)/

  included do
    before_save :assign_identity
    after_save :refresh_calls_identity, if: -> { saved_change_to_identity_key? || saved_change_to_identity_year? }
  end

  def refresh_identity!
    @refresh_identity = true
    save!(validate: false)
  ensure
    @refresh_identity = false
  end

  private

  def assign_identity
    self.acronym_key = comparable(acronym) || (comparable(name) if call?)
    self.url_key = call? ? nil : normalized_address
    self.identity_year = year || takes_place.compact.first&.year || "#{acronym} #{name}"[YEAR]&.to_i || parent&.identity_year
    # An imported item arrives with the identity of the original.
    return if identity_key.present? && !@refresh_identity && (new_record? || (changed & IDENTITY_FIELDS).empty?)

    self.identity_key = same_opportunity&.identity_key || SecureRandom.uuid
  end

  def comparable(text)
    I18n.transliterate(text.to_s).gsub(YEAR, "").gsub(/[^a-zA-Z0-9]/, "").upcase.presence
  end

  def normalized_address
    return if url.blank?

    uri = URI.parse(url)
    address = "#{uri.host.to_s.downcase.delete_prefix("www.")}#{uri.path.to_s.chomp("/")}"
    uri.query.present? ? "#{address}?#{uri.query}" : address
  rescue URI::InvalidURIError
    nil
  end

  def same_opportunity
    # An event without a year could be any edition; a journal has no editions to tell apart.
    return if identity_year.nil? && kind_event?
    return if acronym_key.nil? && url_key.nil?

    candidates = self.class.where(kind: kind, identity_year: identity_year).where.not(id: id).where.not(identity_key: nil)
    matches = []
    matches << candidates.where(acronym_key: acronym_key) if acronym_key
    matches << candidates.where(url_key: url_key) if url_key
    matches.reduce(:or).includes(:parent).order(:id).find do |item|
      compatible?(acronym_key, item.acronym_key) && compatible?(url_key, item.url_key) && same_place?(item)
    end
  end

  def compatible?(mine, other)
    mine.nil? || other.nil? || mine == other
  end

  # Within the same event or journal. An event someone registered on its own may also be a
  # call for someone else, but only an acronym is specific enough to tell.
  def same_place?(item)
    return true unless call? || item.call?
    return parent.identity_key == item.parent.identity_key if call? && item.call?

    kind_event? && acronym.present? && item.acronym.present?
  end

  def refresh_calls_identity
    self.class.where(parent_id: id).each(&:refresh_identity!)
  end
end
