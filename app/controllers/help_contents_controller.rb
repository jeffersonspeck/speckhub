class HelpContentsController < ApplicationController
  before_action :ensure_platform_administrator!, except: :widget
  before_action :set_help_content, only: %i[edit update destroy]

  def index
    @locales = I18n.available_locales.map(&:to_s)
    @routine_keys = HelpContent::ROUTINE_KEYS
    @existing = HelpContent.ordered.index_by { |help_content| [help_content.key, help_content.locale] }
  end

  def new
    @help_content = HelpContent.new(key: params[:key], locale: params[:locale].presence || I18n.locale.to_s)
  end

  def create
    @help_content = HelpContent.new(help_content_params)

    if @help_content.save
      redirect_to help_contents_path, notice: t("help_content.flashes.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @help_content.update(help_content_params)
      redirect_to help_contents_path, notice: t("help_content.flashes.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @help_content.destroy
    redirect_to help_contents_path, notice: t("help_content.flashes.deleted")
  end

  def widget
    @key = params[:key]
    @help_content = HelpContent.for(@key, I18n.locale)
    @can_manage = current_user.admin? || current_user.master?
    @title_text = @help_content&.title || HelpContent.new(key: @key).localized_key
    render layout: false
  end

  private

  def ensure_platform_administrator!
    raise CanCan::AccessDenied unless current_user.admin? || current_user.master?
  end

  def set_help_content
    @help_content = HelpContent.find(params[:id])
  end

  def help_content_params
    params.require(:help_content).permit(:key, :locale, :title, :body, :published)
  end
end
