class GridPdfExporter
  Prawn::Fonts::AFM.hide_m17n_warning = true

  LOGO_MAX_HEIGHT = 50

  def initialize(title:, headers:, rows:, company: nil)
    @title = title
    @headers = headers
    @rows = rows
    @company = company
  end

  def render
    pdf = Prawn::Document.new(page_size: "A4", margin: 30)
    render_logo(pdf)
    pdf.move_down 8
    pdf.text @title, size: 16, style: :bold
    pdf.text I18n.l(Time.current, format: :default), size: 9, color: "666666"
    pdf.move_down 12

    table_data = [@headers] + (@rows.presence || [[""] * @headers.size])
    pdf.table(table_data, header: true, width: pdf.bounds.width) do |table|
      table.row(0).font_style = :bold
      table.row(0).background_color = "EEEEEE"
      table.cells.padding = 6
      table.cells.size = 9
    end

    pdf.render
  end

  private

  def render_logo(pdf)
    logo = @company&.logo
    return unless logo.present?

    CloudStorage.with_local_file(logo) do |logo_path|
      img_width, img_height = FastImage.size(logo_path)
      next unless img_width && img_height

      scale = [LOGO_MAX_HEIGHT.to_f / img_height, 1].min
      width = img_width * scale
      height = img_height * scale
      pdf.image logo_path, at: [0, pdf.cursor], width: width, height: height
      pdf.move_down height + 10
    end
  end
end
