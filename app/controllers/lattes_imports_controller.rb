# Brings a Lattes CV into Speck Hub: read it, decide on one screen where each entry goes and who sees it,
# then import. Nothing is created until the person confirms; everything starts private.
class LattesImportsController < ApplicationController
  before_action :set_lattes_import, only: %i[show update refresh destroy]

  def index
    @lattes_imports = current_user.lattes_imports.recent_first
    @suggested_lattes_id = profile_lattes_id
  end

  def create
    lattes_id = Lattes::Client.extract_id(params[:lattes])
    return redirect_to(lattes_imports_path, alert: t("lattes_import.errors.invalid_id")) if lattes_id.blank?

    lattes_import = current_user.lattes_imports.find_or_initialize_by(lattes_id:)
    lattes_import.refresh!(Lattes::Client.new(lattes_id).fetch.tap { |response| @failed = response.failed_sections })
    redirect_to lattes_import_path(lattes_import), notice: read_notice(lattes_import)
  rescue Lattes::Client::Error => error
    redirect_to lattes_imports_path, alert: error.message
  end

  def show
    @sections = @lattes_import.entries_by_section
    @destination_options = LattesImport.destination_options
    @visibility_options = CurriculumItem.visibilities.keys.map { |value| [t("journey.visibility.#{value}"), value] }
  end

  def update
    @lattes_import.assign_decisions(decision_params)

    if params[:apply].present?
      result = Lattes::Importer.new(@lattes_import).call
      flash[:alert] = result.errors.first(5).join(" · ") if result.errors.any?
      redirect_to lattes_import_path(@lattes_import), notice: t("lattes_import.flashes.imported", count: result.created)
    else
      @lattes_import.save!
      redirect_to lattes_import_path(@lattes_import), notice: t("lattes_import.flashes.saved")
    end
  end

  def refresh
    @lattes_import.refresh!(Lattes::Client.new(@lattes_import.lattes_id).fetch.tap { |response| @failed = response.failed_sections })
    redirect_to lattes_import_path(@lattes_import), notice: read_notice(@lattes_import)
  rescue Lattes::Client::Error => error
    redirect_to lattes_import_path(@lattes_import), alert: error.message
  end

  def destroy
    @lattes_import.destroy!
    redirect_to lattes_imports_path, notice: t("lattes_import.flashes.removed")
  end

  private

  def set_lattes_import
    @lattes_import = current_user.lattes_imports.find(params[:id])
  end

  def decision_params
    raw = params.fetch(:entries, {})
    return {} unless raw.respond_to?(:to_unsafe_h)

    raw.to_unsafe_h.transform_values { |choice| choice.to_h.slice("destination", "visibility") }
  end

  def read_notice(lattes_import)
    notice = t("lattes_import.flashes.read", count: lattes_import.entries.size)
    return notice if @failed.blank?

    "#{notice} #{t("lattes_import.flashes.partial", sections: @failed.map { |key| t("lattes_import.sections.#{key}", default: key) }.join(', '))}"
  end

  def profile_lattes_id
    link = current_user.journey_profile&.profile_links&.joins(:profile_link_type)&.find_by(profile_link_types: { code: "lattes" })
    Lattes::Client.extract_id(link&.url)
  end
end
