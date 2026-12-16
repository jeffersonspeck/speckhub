class NavigationFavoritesController < ApplicationController
  def toggle
    key = params[:key].to_s

    if NavigationItem.find(key).nil?
      redirect_back fallback_location: painel_path, alert: t("app.flashes.invalid_favorite")
      return
    end

    favorite = current_user.navigation_favorites.find_by(key: key)
    if favorite
      favorite.destroy!
    else
      current_user.navigation_favorites.create!(key: key)
    end

    redirect_back fallback_location: painel_path
  end
end
