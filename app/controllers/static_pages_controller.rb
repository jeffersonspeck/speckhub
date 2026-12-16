class StaticPagesController < ApplicationController
  skip_before_action :authenticate_user!

  def home
    @about_content = AboutContent.for(I18n.locale)
    @supporters = Supporter.active.with_attached_logo.ordered
  end

  def about_us
    @about_content = AboutContent.for(I18n.locale)
  end

  def termosdeuso
  end  
  
  def politicadeprivacidade
  end  

  def speck
    # content_for(:title, "Speck Applications")    
  end

  def about
  end

  def download
  end
end