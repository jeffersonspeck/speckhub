class CompanyLogoUploader < ApplicationUploader

  # Diretório onde os arquivos serão armazenados
  def upload_dir
    "uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

  # Extensões permitidas
  def extension_allowlist
    %w[jpg jpeg png webp gif]
  end

  # Tamanho máximo do arquivo
  # SVG is not accepted: it can carry scripts and would run on this site's domain.
  def content_type_allowlist
    [%r{\Aimage/(jpeg|png|webp|gif)\z}]
  end

  def size_range
    1..5.megabytes
  end
end
