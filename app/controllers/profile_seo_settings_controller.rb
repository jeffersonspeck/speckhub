class ProfileSeoSettingsController < ApplicationController
  before_action :authorize_admin!
  before_action :set_profile_seo_setting

  def edit; end

  def update
    @profile_seo_setting.updated_by = current_user
    if @profile_seo_setting.update(profile_seo_setting_params)
      redirect_to edit_profile_seo_setting_path, notice: t("admin.profile_seo.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def authorize_admin!
    authorize! :manage, ProfileSeoSetting
  end

  def set_profile_seo_setting
    @profile_seo_setting = ProfileSeoSetting.current
  end

  def profile_seo_setting_params
    params.require(:profile_seo_setting).permit(
      :site_name, :title_template, :description_template, :keywords,
      :default_image_url, :google_site_verification, :allow_indexing
    )
  end
end
