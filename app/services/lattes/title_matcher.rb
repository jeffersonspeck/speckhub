module Lattes
  # Finds, for each Lattes title, the closest title already in the person's curriculum or research.
  # Uses the Dice coefficient over character pairs of the normalized title, which tolerates accents,
  # punctuation, extra spaces and small wording changes.
  class TitleMatcher
    LIKELY_SAME = 0.85
    SIMILAR = 0.6
    STOPWORDS = %w[a o as os de da do das dos e em no na nos nas um uma para por com the of in on and for to an].freeze

    Candidate = Data.define(:type, :id, :title, :normalized, :pairs)

    def self.normalize(text)
      I18n.transliterate(text.to_s).downcase.gsub(/[^a-z0-9]+/, " ").split.reject { |word| STOPWORDS.include?(word) }.join(" ")
    end

    def initialize(user)
      @candidates = build(user.curriculum_items.pluck(:id, :title), "CurriculumItem") +
                    build(user.research_projects.pluck(:id, :title), "ResearchProject")
    end

    # Returns { "type", "id", "title", "score" } for the best match at or above SIMILAR, or nil.
    def best_match(title)
      normalized = self.class.normalize(title)
      return nil if normalized.blank?

      pairs = pairs_of(normalized)
      best = nil
      best_score = 0.0
      @candidates.each do |candidate|
        score = candidate.normalized == normalized ? 1.0 : dice(pairs, candidate.pairs)
        next unless score > best_score

        best = candidate
        best_score = score
      end
      return nil if best.nil? || best_score < SIMILAR

      { "type" => best.type, "id" => best.id, "title" => best.title, "score" => best_score.round(2) }
    end

    private

    def build(rows, type)
      rows.filter_map do |id, title|
        normalized = self.class.normalize(title)
        Candidate.new(type:, id:, title:, normalized:, pairs: pairs_of(normalized)) if normalized.present?
      end
    end

    def pairs_of(text)
      compact = text.delete(" ")
      return Hash.new(0).tap { |counts| counts[compact] += 1 } if compact.length < 2

      compact.each_char.each_cons(2).each_with_object(Hash.new(0)) { |pair, counts| counts[pair.join] += 1 }
    end

    def dice(left, right)
      total = left.values.sum + right.values.sum
      return 0.0 if total.zero?

      shared = left.sum { |pair, count| [count, right[pair]].min }
      (2.0 * shared) / total
    end
  end
end
