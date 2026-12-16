# Turns images that an editor embedded as base64 text (data:image/...;base64,...) into stored
# files, leaving only their link in the HTML. Images that are too large, of a type that is not
# accepted or that do not decode are removed, so binary data never lands in a text column.
class InlineImages
  DATA_URI = %r{\Adata:(image/[a-z0-9.+-]+);base64,(.+)\z}im
  MARKER = "data:image/".freeze

  def self.present?(value)
    value.is_a?(String) && value.include?(MARKER)
  end

  # Returns the HTML with every embedded image replaced; the original when there is none.
  def self.extract(html, user: nil)
    return html unless present?(html)

    fragment = Nokogiri::HTML::DocumentFragment.parse(html)
    fragment.css("img[src^='data:'], img[src^='DATA:']").each do |img|
      path = store(img["src"], user)
      path ? img["src"] = path : img.remove
    end
    fragment.to_html
  end

  def self.store(src, user)
    match = DATA_URI.match(src.to_s.strip)
    return unless match

    content_type = match[1].downcase
    data = Base64.strict_decode64(match[2].gsub(/\s+/, ""))
    return unless EditorImage.acceptable?(content_type, data.bytesize)

    image = EditorImage.new(user: user)
    image.file.attach(io: StringIO.new(data), filename: "imagem.#{Rack::Mime::MIME_TYPES.invert[content_type]&.delete('.') || 'png'}", content_type: content_type, identify: false)
    image.save ? image.path : nil
  rescue ArgumentError
    nil
  end
  private_class_method :store
end
