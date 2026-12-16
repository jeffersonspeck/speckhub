class PublicProfilesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show research]

  def show
    @profile = JourneyProfile.where(public: true).includes(:user).find_by!(slug: params[:slug])
    @user = @profile.user
    @profile.increment!(:views_count) unless current_user == @user
    load_public_content
    apply_profile_metadata(indexable: true)
  end

  def mine
    @user = current_user
    @profile = @user.journey_profile || @user.build_journey_profile
    @profile_preview = true
    load_public_content
    apply_profile_metadata(indexable: false)
    render :show
  end

  def research
    @profile = JourneyProfile.where(public: true).includes(:user).find_by!(slug: params[:slug])
    @user = @profile.user
    raise ActiveRecord::RecordNotFound unless @profile.show_research?

    @research_project = @user.research_projects.publicly_listed
      .includes(:journey_category, :research_contributors, files_attachments: :blob, research_institutions: :company)
      .find(params[:research_project_id])
    @research_project.increment!(:views_count) unless current_user == @user
    apply_profile_metadata(indexable: true)
    @meta_title = "#{@research_project.title} · #{@user.name}"
    @canonical_url = public_profile_research_url(@profile.slug, @research_project)
  end

  private

  def load_public_content
    @research_projects = @profile.show_research? ? @user.research_projects.publicly_listed.includes(:journey_category, :research_contributors, research_institutions: :company).prioritized.to_a : []
    @curriculum_items = if @profile.show_curriculum?
      @user.curriculum_items.visibility_public_record
        .includes(:curriculum_item_type, :journey_category, :company, :event, document_attachment: :blob, curriculum_item_members: :company)
        .joins(:curriculum_item_type)
        .order("curriculum_item_types.position ASC", "curriculum_item_types.name ASC", priority: :desc, ended_on: :desc, updated_at: :desc)
        .to_a
    else
      []
    end
    @institution_links = if @profile.show_institutions?
      @user.company_users.where(status: %i[pending accepted]).joins(:company).where(companies: { active: true }).includes(:company, :company_role).order("companies.name").to_a
    else
      []
    end
    @profile_links = @profile.show_links? ? @profile.profile_links.includes(:profile_link_type).to_a : []
    @external_links = PublicProfiles::ExternalLinks.new(@profile_links, @profile.bio).call
    @follow = current_user&.follows&.find_by(followable: @user)
    build_journey_category_sections
    load_highlights
    @institution_roles = institution_roles
    @profile_stats = profile_stats
  end

  def build_journey_category_sections
    research_by_category = @research_projects.group_by(&:journey_category_id)
    curriculum_by_category = @curriculum_items.group_by(&:journey_category_id)
    category_keys = @user.journey_categories.to_a.map { |category| [category, category.id] } + [[nil, nil]]

    @journey_category_sections = category_keys.filter_map do |category, key|
      research = research_by_category[key] || []
      # A publication registered both as research and as a résumé item is listed once.
      research_titles = research.map { |project| normalized_title(project.title) }
      curriculum = (curriculum_by_category[key] || []).reject { |item| normalized_title(item.title).in?(research_titles) }
      next if research.empty? && curriculum.empty?

      { category: category, research: research, curriculum: curriculum, curriculum_groups: curriculum.group_by(&:curriculum_item_type) }
    end

    @default_journey_category_section =
      @journey_category_sections.find { |section| publications_section?(section) } ||
      @journey_category_sections.find { |section| publication_items_section?(section) } ||
      @journey_category_sections.first
    # The tab that opens first is also the first one in the row.
    @journey_category_sections.unshift(@journey_category_sections.delete(@default_journey_category_section)) if @default_journey_category_section
  end

  # The numbers of the header count exactly what the lists below show.
  def profile_stats
    stats = []
    stats << [:publications, @journey_category_sections.sum { |section| section[:research].size }] if @profile.show_research?
    stats << [:curriculum, @journey_category_sections.sum { |section| section[:curriculum].size }] if @profile.show_curriculum?
    stats << [:institutions, @institution_links.size] if @profile.show_institutions?
    stats << [:followers, @user.followers.count]
    stats << [:views, @profile.views_count]
    stats
  end

  def load_highlights
    today = Date.current
    @ongoing_highlight = @curriculum_items
      .select { |item| item.started_on && (item.ended_on.nil? || item.ended_on > today) }
      .max_by { |item| [item.curriculum_item_type.code == "education" ? 1 : 0, item.ended_on.nil? ? 1 : 0, item.started_on] }
    @research_highlight = @research_projects.first
  end

  # What the person does at each institution: an ongoing résumé item there, or the role of the link.
  def institution_roles
    today = Date.current
    @institution_links.to_h do |link|
      item = @curriculum_items
        .select { |candidate| candidate.company_id == link.company_id && (candidate.ended_on.nil? || candidate.ended_on > today) }
        .max_by { |candidate| candidate.started_on || Date.new(1900) }
      [link.id, item&.title || link.company_role&.name]
    end
  end

  def normalized_title(title)
    I18n.transliterate(title.to_s).downcase.gsub(/[^a-z0-9]+/, " ").squish
  end

  def publications_section?(section)
    category_name = I18n.transliterate(section[:category]&.name.to_s).downcase
    category_name.in?(%w[publicacao publicacoes publication publications])
  end

  def publication_items_section?(section)
    section[:curriculum_groups].keys.any? { |item_type| item_type.code == "publication" }
  end

  def apply_profile_metadata(indexable:)
    @meta_title = @profile_seo_setting.title_for(user: @user, profile: @profile)
    @meta_description = @profile_seo_setting.description_for(user: @user, profile: @profile)
    @meta_keywords = ActionView::Base.full_sanitizer.sanitize(@profile_seo_setting.keywords.to_s)
    @meta_image = @profile_seo_setting.default_image_url
    @robots_content = indexable && @profile_seo_setting.allow_indexing? ? "index, follow" : "noindex, nofollow"
    @canonical_url = public_profile_url(@profile.slug) if indexable
  end
end
