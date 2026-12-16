class SeoController < ApplicationController
  skip_before_action :authenticate_user!

  def sitemap
    @profiles = if @profile_seo_setting.allow_indexing?
      JourneyProfile.where(public: true).includes(:user).order(updated_at: :desc)
    else
      JourneyProfile.none
    end

    response.headers["Cache-Control"] = "public, max-age=3600"
  end

  def robots
    profile_rule = @profile_seo_setting.allow_indexing? ? "Allow: /p/" : "Disallow: /p/"
    content = <<~ROBOTS
      User-agent: *
      #{profile_rule}
      Disallow: /meu-perfil
      Disallow: /painel
      Disallow: /users

      Sitemap: #{sitemap_url(format: :xml)}
    ROBOTS

    render plain: content, content_type: "text/plain"
  end
end
