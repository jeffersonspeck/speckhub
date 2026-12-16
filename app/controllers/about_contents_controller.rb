class AboutContentsController < ApplicationController
  before_action :authorize_admin!
  before_action :set_about_contents

  def edit; end

  def update
    @about_contents.each { |content| content.assign_attributes(content_params(content.locale)) }

    if @about_contents.map(&:valid?).all?
      AboutContent.transaction { @about_contents.each(&:save!) }
      redirect_to edit_about_content_path, notice: t("admin.about_content.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def authorize_admin!
    authorize! :manage, AboutContent
  end

  def set_about_contents
    @about_contents = AboutContent.all_locales
  end

  def content_params(locale)
    params.require(:about_contents).require(locale).permit(:title, :body)
  end
end
