# Receives the images placed in any text editor and answers with the link that the text keeps.
class EditorImagesController < ApplicationController
  def create
    file = params[:file]
    unless file.respond_to?(:content_type) && EditorImage.acceptable?(file.content_type, file.size)
      return render json: { error: t("editor_images.invalid", size: EditorImage::MAX_SIZE / 1.megabyte) }, status: :unprocessable_entity
    end

    image = EditorImage.new(user: current_user)
    image.file.attach(file)
    if image.save
      render json: { location: image.path }, status: :created
    else
      render json: { error: t("editor_images.invalid", size: EditorImage::MAX_SIZE / 1.megabyte) }, status: :unprocessable_entity
    end
  end
end
