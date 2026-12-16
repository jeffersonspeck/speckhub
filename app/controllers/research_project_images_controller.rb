class ResearchProjectImagesController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_research_project

  def index
    images = @research_project.files.select { |file| file.content_type.to_s.start_with?("image/") }
    render json: { images: images.map { |file| { url: rails_blob_path(file, disposition: "inline"), name: file.filename.to_s } } }
  end

  def create
    file = params[:file]
    return render json: { error: t("journey.research.delphi.portal.image_invalid") }, status: :unprocessable_entity unless file.respond_to?(:content_type) && EditorImage.acceptable?(file.content_type, file.size)

    @research_project.files.attach(file)
    blob = @research_project.files.last.blob
    render json: { location: rails_blob_path(blob, disposition: "inline") }
  end

  private

  def set_research_project
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
  end
end
