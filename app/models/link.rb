class Link < ApplicationRecord
  belongs_to :company
  belongs_to :creator, class_name: "User", foreign_key: "created_by"
  before_create :generate_token
  attr_readonly :token  
  after_initialize :set_defaults, unless: :persisted?  

  validates :original_url, presence: true, format: URI::regexp(%w[http https])

  def short_url
    # host = if Rails.env.production?
    #   'www.speck.app.br'
    # else
    #   'localhost:3000'
    # end

    Rails.application.routes.url_helpers.redirect_link_url(token: token, host: Rails.application.config.base_url)
  end

  def qr_code_svg
    url = use_redirect ? short_url : original_url
    qr = RQRCode::QRCode.new(url)

    qr.as_svg(
      offset: 0,
      color: '000',
      shape_rendering: 'crispEdges',
      module_size: 6,
      standalone: true
    ).html_safe
  end


  def set_defaults
    self.use_redirect = true if use_redirect.nil?
  end  

  private

  def generate_token
    self.token = SecureRandom.hex(4) if token.blank?
  end
end
