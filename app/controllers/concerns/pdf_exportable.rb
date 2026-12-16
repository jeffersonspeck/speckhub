module PdfExportable
  extend ActiveSupport::Concern

  def export_grid_pdf(title:, headers:, rows:, filename: "relatorio", company: selected_company)
    pdf_data = GridPdfExporter.new(title: title, headers: headers, rows: rows, company: company).render
    send_data pdf_data, filename: "#{filename}.pdf", type: "application/pdf", disposition: "inline"
  end
end
