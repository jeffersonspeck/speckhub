class ReadingCirclesController < ApplicationController
  include AttachmentMerging
  include ResearchProjectAccess

  READ_ACTIONS = %i[show report_pdf].freeze

  before_action :ensure_personal_area!
  before_action :set_readable_research_project, only: READ_ACTIONS
  before_action :set_accessible_research_project, except: [:mine, *READ_ACTIONS]
  before_action :set_reading_circle, only: %i[show edit update destroy close reopen toggle_open_link report_pdf]

  def mine
    accessible_project_ids = ResearchProject.owned_or_contributed_by(current_user).select(:id)
    @managed_circles = ReadingCircle.where(research_project_id: accessible_project_ids)
                                    .includes(:research_project).order(status: :asc, created_at: :desc)
    @participations = current_user.reading_circle_participants.where.not(status: :removed)
                                  .includes(reading_circle: :research_project).order(created_at: :desc)
  end

  def show
    @participants = @reading_circle.active_participants.ordered.includes(reading_circle_analysis: { attachments_attachments: :blob })
    @new_participant = @reading_circle.reading_circle_participants.new
  end

  def new
    @reading_circle = @research_project.reading_circles.new(open_link_enabled: true)
  end

  def create
    @reading_circle = @research_project.reading_circles.new(reading_circle_params)
    @reading_circle.user = current_user
    if @reading_circle.save
      redirect_to research_project_reading_circle_path(@research_project, @reading_circle), notice: t("reading_circles.flashes.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    files = merged_attachments(@reading_circle, :files, params[:reading_circle])
    if @reading_circle.update(reading_circle_params.merge(files: files))
      redirect_to research_project_reading_circle_path(@research_project, @reading_circle), notice: t("reading_circles.flashes.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @reading_circle.destroy!
    redirect_to research_project_path(@research_project, anchor: "rodas-de-leitura"), notice: t("reading_circles.flashes.removed")
  end

  def close
    @reading_circle.close!(params.dig(:reading_circle, :conclusion))
    redirect_to research_project_reading_circle_path(@research_project, @reading_circle), notice: t("reading_circles.flashes.closed")
  end

  def reopen
    @reading_circle.reopen!
    redirect_to research_project_reading_circle_path(@research_project, @reading_circle), notice: t("reading_circles.flashes.reopened")
  end

  def toggle_open_link
    @reading_circle.update!(open_link_enabled: !@reading_circle.open_link_enabled?)
    redirect_to research_project_reading_circle_path(@research_project, @reading_circle, anchor: "participantes"),
                notice: t(@reading_circle.open_link_enabled? ? "reading_circles.flashes.open_link_enabled" : "reading_circles.flashes.open_link_disabled")
  end

  def report_pdf
    anonymize = params[:anonymize].present?
    pdf_data = ReadingCirclePdfExporter.new(@reading_circle, anonymize: anonymize).render
    filename = anonymize ? "roda_de_leitura_#{@reading_circle.id}_anonimizada.pdf" : "roda_de_leitura_#{@reading_circle.id}.pdf"
    send_data pdf_data, filename: filename, type: "application/pdf", disposition: "inline"
  end

  private

  def set_readable_research_project
    @research_project = find_readable_research_project(params[:research_project_id])
  end

  def set_accessible_research_project
    @research_project = find_editable_research_project(params[:research_project_id])
  end

  def set_reading_circle
    @reading_circle = @research_project.reading_circles.find(params[:id])
  end

  def reading_circle_params
    params.require(:reading_circle).permit(:title, :description, :due_date, :open_link_enabled, files: [])
  end
end
