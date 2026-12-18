class DelphiStudyPdfExporter
  Prawn::Fonts::AFM.hide_m17n_warning = true

  def initialize(delphi_study, anonymize: false)
    @study = delphi_study
    @anonymize = anonymize
  end

  def render
    pdf = Prawn::Document.new(page_size: "A4", margin: 40)
    render_header(pdf)
    render_overview(pdf)
    render_participants(pdf)
    @study.delphi_rounds.ordered.each { |round| render_round(pdf, round) }
    pdf.render
  end

  private

  def render_header(pdf)
    pdf.text @study.title, size: 18, style: :bold
    pdf.text @study.research_project.title, size: 10, color: "666666"
    pdf.text I18n.t("journey.research.delphi.variants.#{@study.variant}"), size: 10, color: "666666"
    if @study.estimated_start_date.present? || @study.estimated_end_date.present?
      pdf.text I18n.t("journey.research.delphi.fields.estimated_period", start: format_date(@study.estimated_start_date), end: format_date(@study.estimated_end_date)), size: 9, color: "666666"
    end
    if @anonymize
      pdf.move_down 4
      pdf.text I18n.t("journey.research.delphi.anonymized.report_badge"), size: 9, style: :italic, color: "9A6700"
    end
    pdf.move_down 6
    pdf.stroke_color "CCCCCC"
    pdf.stroke_horizontal_rule
    pdf.stroke_color "000000"
    pdf.move_down 10
  end

  def render_overview(pdf)
    pdf.text I18n.t("journey.research.delphi.consolidation.title"), size: 13, style: :bold
    pdf.move_down 4

    rows = [
      [I18n.t("journey.research.delphi.consolidation.fields.consensus"), "#{@study.consensus_threshold}%"],
      ["Escala", "#{@study.scale_min} – #{@study.scale_max}"],
      [I18n.t("journey.research.delphi.rounds.title"), @study.delphi_rounds.count.to_s],
      [I18n.t("journey.research.delphi.participants.title"), @study.active_participants.count.to_s],
      ["Status", I18n.t("journey.research.delphi.statuses.#{@study.status}")],
      ["Gerado em", I18n.l(Time.current, format: :default)]
    ]
    if @study.estimated_start_date.present? || @study.estimated_end_date.present?
      rows.insert(2, [I18n.t("journey.research.delphi.fields.estimated_period_short"), "#{format_date(@study.estimated_start_date)} – #{format_date(@study.estimated_end_date)}"])
    end
    if @study.delphi_participant_groups.any?
      rows << [I18n.t("journey.research.delphi.groups.label"), @study.delphi_participant_groups.ordered.pluck(:name).join(", ")]
    end
    pdf.table(rows, cell_style: { size: 10, padding: [3, 8, 3, 0], borders: [] })

    if @study.objective.present?
      pdf.move_down 8
      pdf.text I18n.t("journey.research.delphi.fields.objective"), size: 11, style: :bold
      pdf.text strip_html(@study.objective), size: 10
    end

    if @study.description.present?
      pdf.move_down 8
      pdf.text I18n.t("journey.research.delphi.fields.description"), size: 11, style: :bold
      pdf.text strip_html(@study.description), size: 10
    end

    pdf.move_down 16
  end

  def render_participants(pdf)
    pdf.text I18n.t("journey.research.delphi.participants.title"), size: 13, style: :bold
    pdf.move_down 4

    has_groups = @study.delphi_participant_groups.any?

    if @anonymize
      header_row = [I18n.t("journey.research.delphi.public_results.respondent"), I18n.t("journey.research.delphi.participants.fields.qualifications"), I18n.t("journey.research.delphi.participants.fields.status")]
      header_row.insert(2, I18n.t("journey.research.delphi.groups.column")) if has_groups

      rows = @study.delphi_participants.real.ordered.map do |participant|
        row = [participant_label(participant), participant.qualifications.presence || "—"]
        row << (participant.delphi_participant_group&.name || "—") if has_groups
        row << I18n.t("journey.research.delphi.participants.statuses.#{participant.status}")
        row
      end
      rows = [(["—", "—"] + (has_groups ? ["—"] : []) + ["—"])] if rows.empty?
    else
      header_row = ["Nome", "E-mail", "Origem", "Situação"]
      header_row << I18n.t("journey.research.delphi.groups.column") if has_groups

      rows = @study.delphi_participants.real.ordered.map do |participant|
        row = [
          participant.name,
          participant.email,
          participant.registered? ? I18n.t("journey.research.delphi.participants.registered") : I18n.t("journey.research.delphi.participants.guest"),
          I18n.t("journey.research.delphi.participants.statuses.#{participant.status}")
        ]
        row << (participant.delphi_participant_group&.name || "—") if has_groups
        row
      end
      rows = [(["—", "—", "—", "—"] + (has_groups ? ["—"] : []))] if rows.empty?
    end

    pdf.table([header_row] + rows, header: true, width: pdf.bounds.width) do |table|
      table.row(0).font_style = :bold
      table.row(0).background_color = "EEEEEE"
      table.cells.size = 9
      table.cells.padding = 5
    end
    pdf.move_down 16
  end

  def render_round(pdf, round)
    pdf.start_new_page if pdf.cursor < 160

    pdf.text I18n.t("journey.research.delphi.rounds.number_label", number: round.number), size: 14, style: :bold
    status_label = I18n.t("journey.research.delphi.rounds.statuses.#{round.status}")
    consensus_label = round.closed? ? (round.consensus_reached? ? I18n.t("journey.research.delphi.rounds.consensus_reached") : I18n.t("journey.research.delphi.rounds.consensus_not_reached")) : nil
    responded, expected = round.response_progress
    progress_label = "#{responded}/#{expected} respostas"
    pdf.text [status_label, consensus_label, progress_label].compact.join(" · "), size: 10, color: "666666"

    if round.estimated_start_date.present? || round.estimated_end_date.present?
      pdf.text I18n.t("journey.research.delphi.fields.estimated_period", start: format_date(round.estimated_start_date), end: format_date(round.estimated_end_date)), size: 9, color: "666666"
    end

    if round.instructions.present?
      pdf.move_down 2
      pdf.text strip_html(round.instructions), size: 9, color: "444444"
    end
    pdf.move_down 8

    if @study.responses_hidden_for?(round)
      pdf.text I18n.t("journey.research.delphi.hidden_mode.pdf_hidden"), size: 9, style: :italic, color: "666666"
      round.delphi_statements.ordered.each { |statement| pdf.text strip_html(statement.body), size: 11, style: :bold }
    else
      round.delphi_statements.ordered.each { |statement| render_statement(pdf, statement) }
    end
    pdf.move_down 12
  end

  def render_statement(pdf, statement)
    pdf.start_new_page if pdf.cursor < 120

    pdf.text strip_html(statement.body), size: 11, style: :bold

    stats = statement.statistics
    if stats[:median].present?
      line = [
        "#{I18n.t('journey.research.delphi.consolidation.fields.median')}: #{stats[:median]}",
        "#{I18n.t('journey.research.delphi.consolidation.fields.iqr')}: #{stats[:iqr]}",
        "#{I18n.t('journey.research.delphi.consolidation.fields.agreement')}: #{stats[:percent_agreement]}%",
        stats[:consensus_reached] ? I18n.t("journey.research.delphi.consolidation.yes") : I18n.t("journey.research.delphi.consolidation.no")
      ].join("   ")
      pdf.text line, size: 9, color: "444444"

      groups = @study.delphi_participant_groups.ordered
      if groups.any?
        pdf.move_down 2
        group_rows = groups.filter_map do |group|
          group_stats = statement.statistics(participant_ids: group.delphi_participants.real.pluck(:id))
          next if group_stats[:median].nil?

          [group.name, group_stats[:median], group_stats[:iqr], "#{group_stats[:percent_agreement]}%"]
        end
        if group_rows.any?
          header = [I18n.t("journey.research.delphi.groups.column"), I18n.t("journey.research.delphi.consolidation.fields.median"), I18n.t("journey.research.delphi.consolidation.fields.iqr"), I18n.t("journey.research.delphi.consolidation.fields.agreement")]
          pdf.table([header] + group_rows, header: true, width: pdf.bounds.width * 0.7) do |table|
            table.row(0).font_style = :bold
            table.row(0).background_color = "FAFAFA"
            table.cells.size = 8
            table.cells.padding = 3
            table.cells.borders = []
          end
        end
      end
    end

    responses = statement.delphi_responses.real.includes(:delphi_participant)
    responses = @anonymize ? responses.sort_by { |r| participant_number(r.delphi_participant) } : responses.sort_by { |r| r.delphi_participant.name }
    if responses.any?
      pdf.move_down 3
      has_groups = @study.delphi_participant_groups.any?
      header_row = ["Participante", "Nota", "Comentário"]
      header_row.insert(1, I18n.t("journey.research.delphi.groups.column")) if has_groups

      rows = responses.map do |response|
        row = [@anonymize ? participant_label(response.delphi_participant) : response.delphi_participant.name]
        row << (response.delphi_participant.delphi_participant_group&.name || "—") if has_groups
        row << (response.score || I18n.t("journey.research.delphi.statements.no_score"))
        row << (strip_html(response.comment.to_s).presence || "—")
        row
      end
      name_width = has_groups ? 0.24 : 0.28
      group_width = has_groups ? 0.16 : 0
      score_width = 0.1
      comment_width = 1 - name_width - group_width - score_width
      column_widths = [pdf.bounds.width * name_width]
      column_widths << pdf.bounds.width * group_width if has_groups
      column_widths << pdf.bounds.width * score_width
      column_widths << pdf.bounds.width * comment_width

      pdf.table([header_row] + rows, header: true, width: pdf.bounds.width, column_widths: column_widths) do |table|
        table.row(0).font_style = :bold
        table.row(0).background_color = "F5F5F5"
        table.cells.size = 8
        table.cells.padding = 4
      end
    end
    pdf.move_down 10
  end

  def participant_number(participant)
    @study.anonymized_participant_number(participant)
  end

  def participant_label(participant)
    I18n.t("journey.research.delphi.anonymized.participant_label", number: participant_number(participant))
  end

  def strip_html(html)
    ActionView::Base.full_sanitizer.sanitize(html.to_s).gsub("&nbsp;", " ").squish
  end

  def format_date(date)
    date.present? ? I18n.l(date, format: :default) : "—"
  end
end
