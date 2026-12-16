class CertificateBackgroundImageUploader < ApplicationUploader
  include CarrierWave::MiniMagick

  #process resize_to_fit: [1200, 800] # Redimensiona a imagem

  def upload_dir
    "uploads/certificate_backgrounds/#{model.id}"
  end

  def extension_allowlist
    %w[jpg jpeg png]
  end

  def content_type_allowlist
    [%r{\Aimage/(jpeg|png)\z}]
  end

  def size_range
    1..10.megabytes
  end
end
