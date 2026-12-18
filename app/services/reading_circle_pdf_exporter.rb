# Printable report of a reading circle: the proposed text, every analysis sent and the conclusion.
# Anonymized mode replaces names with "Participante N" (stable, by joining order), leaves out e-mails
# and lists only how many files were attached, since file names often carry the author's name.
class ReadingCirclePdfExporter
  Prawn::Fonts::AFM.hide_m17n_warning = true

  def initialize(reading_circle, anonymize: false)
    @circle = reading_circle
    @anonymize = anonymize
  end

  def render
    pdf = Prawn::Document.new(page_size: "A4", margin: 40, info: { Title: @circle.title })
    render_header(pdf)
    render_text(pdf)
    render_analyses(pdf)
    render_conclusion(pdf)
    render_page_numbers(pdf)
    pdf.render
  end

  private

  def render_header(pdf)
    pdf.text safe(@circle.title), size: 18, style: :bold
    pdf.text safe("#{t("title")} · #{@circle.research_project.title}"), size: 10, color: "666666"
    meta = ["#{t("pdf.status")}: #{t("statuses.#{@circle.status}")}"]
    meta << t("due_date_label", date: I18n.l(@circle.due_date, format: :default)) if @circle.due_date.present?
    meta << "#{t("pdf.generated_at")}: #{I18n.l(Time.current, format: :default)}"
    pdf.text safe(meta.join(" · ")), size: 9, color: "666666"
    if @anonymize
      pdf.move_down 4
      pdf.text safe(t("pdf.anonymized_badge")), size: 9, style: :italic, color: "9A6700"
    end
    pdf.move_down 6
    rule(pdf)
  end

  def render_text(pdf)
    return if @circle.description.blank? && !@circle.files.attached?

    pdf.text safe(t("text_title")), size: 13, style: :bold
    pdf.move_down 4
    pdf.text safe(plain_text(@circle.description)), size: 10, leading: 2 if @circle.description.present?
    if @circle.files.attached?
      pdf.move_down 4
      pdf.text safe("#{t("fields.files")}: #{@circle.files.map { |file| file.filename.to_s }.join(", ")}"), size: 9, color: "444444"
    end
    pdf.move_down 12
  end

  def render_analyses(pdf)
    participants = @circle.submitted_participants.includes(reading_circle_analysis: { attachments_attachments: :blob }).to_a
    pdf.text safe("#{t("analyses.title")} (#{participants.size})"), size: 13, style: :bold
    pdf.move_down 6

    if participants.empty?
      pdf.text safe(t("analyses.empty")), size: 10, color: "666666"
      pdf.move_down 12
      return
    end

    participants.each do |participant|
      analysis = participant.reading_circle_analysis
      pdf.text safe(author_label(participant)), size: 11, style: :bold
      pdf.text safe(t("analyses.sent_at", date: I18n.l(participant.submitted_at, format: :long))), size: 8, color: "666666"
      pdf.move_down 3
      pdf.text safe(plain_text(analysis.body)), size: 10, leading: 2 if analysis&.visible_body?
      if analysis&.attachments&.attached?
        pdf.move_down 3
        pdf.text safe(attachments_line(analysis)), size: 8, color: "444444"
      end
      pdf.move_down 8
      rule(pdf)
    end
  end

  def render_conclusion(pdf)
    pdf.text safe(t("conclusion.title")), size: 13, style: :bold
    pdf.move_down 4
    if @circle.conclusion.present?
      pdf.text safe(plain_text(@circle.conclusion)), size: 10, leading: 2
    else
      pdf.text safe(@circle.closed? ? t("conclusion.empty") : t("pdf.still_open")), size: 10, color: "666666"
    end
  end

  def render_page_numbers(pdf)
    pdf.number_pages "<page>/<total>", at: [pdf.bounds.right - 50, 0], width: 50, align: :right, size: 8, color: "999999"
  end

  def author_label(participant)
    return t("pdf.participant_label", number: @circle.anonymized_participant_number(participant)) if @anonymize

    participant.email.present? ? "#{participant.name} <#{participant.email}>" : participant.name
  end

  def attachments_line(analysis)
    return t("pdf.attachments_count", count: analysis.attachments.size) if @anonymize

    "#{t("pdf.attachments")}: #{analysis.attachments.map { |file| file.filename.to_s }.join(", ")}"
  end

  def rule(pdf)
    pdf.stroke_color "DDDDDD"
    pdf.stroke_horizontal_rule
    pdf.stroke_color "000000"
    pdf.move_down 10
  end

  # Rich text to plain paragraphs: block ends become line breaks, then tags are removed.
  def plain_text(html)
    with_breaks = html.to_s.gsub(%r{<br\s*/?>}i, "\n").gsub(%r{</(p|div|li|h\d|blockquote)>}i, "\n").gsub(/<li[^>]*>/i, "• ")
    text = ActionView::Base.full_sanitizer.sanitize(with_breaks).gsub("&nbsp;", " ")
    text = CGI.unescapeHTML(text)
    text.lines.map(&:squish).join("\n").gsub(/\n{3,}/, "\n\n").strip
  end

  # The built-in PDF fonts only cover Windows-1252; anything else (emoji, CJK) becomes "?" instead of failing.
  def safe(text)
    text.to_s.encode("Windows-1252", invalid: :replace, undef: :replace, replace: "?").encode("UTF-8")
  end

  def t(key, **options)
    I18n.t("reading_circles.#{key}", **options)
  end
end
