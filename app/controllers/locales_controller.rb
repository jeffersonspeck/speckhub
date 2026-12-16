class LocalesController < ApplicationController
  skip_before_action :authenticate_user!

  def update
    locale = params[:locale].to_s

    if ApplicationController::SUPPORTED_LOCALES.include?(locale)
      cookies.permanent[:locale] = { value: locale, same_site: :lax }
    end

    redirect_back fallback_location: hub_home_path
  end
end
