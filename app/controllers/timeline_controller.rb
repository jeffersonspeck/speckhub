class TimelineController < ApplicationController
  PER_PAGE = 25

  def index
    followed_profiles = JourneyProfile
      .where(
        public: true,
        user_id: current_user.follows.where(followable_type: "User").select(:followable_id)
      )
      .includes(:user)

    profiles_by_user_id = followed_profiles.index_by(&:user_id)
    followed_company_ids = current_user.follows.where(followable_type: "Company").select(:followable_id)

    entries = []
    entries.concat(research_entries(profiles_by_user_id))
    entries.concat(research_update_entries)
    entries.concat(curriculum_entries(profiles_by_user_id))
    entries.concat(discussion_entries(profiles_by_user_id))
    entries.concat(event_entries(followed_company_ids))

    ordered_entries = entries.sort_by { |entry| [entry[:at], entry[:item].id] }.reverse
    @entries = Kaminari.paginate_array(ordered_entries).page(params[:page]).per(PER_PAGE)
  end

  private

  def research_entries(profiles_by_user_id)
    profiles = profiles_by_user_id.values.select(&:show_research?).index_by(&:user_id)

    ResearchProject
      .where(user_id: profiles.keys, visibility: :public_record)
      .includes(:user, research_institutions: :company)
      .map do |item|
        timeline_entry(
          :research,
          item,
          item.user,
          item.created_at,
          url: public_profile_research_path(profiles.fetch(item.user_id).slug, item),
          body: item.summary
        )
      end
  end

  def research_update_entries
    research_project_ids = ResearchProject.owned_or_contributed_by(current_user).select(:id)

    ResearchProjectUpdate
      .where(research_project_id: research_project_ids)
      .includes(:user, research_project: { research_institutions: :company })
      .map do |item|
        timeline_entry(
          :research_update,
          item,
          item.user,
          item.created_at,
          url: research_project_path(item.research_project, anchor: "update-#{item.id}"),
          body: item.body
        )
      end
  end

  def curriculum_entries(profiles_by_user_id)
    profiles = profiles_by_user_id.values.select(&:show_curriculum?).index_by(&:user_id)

    CurriculumItem
      .where(user_id: profiles.keys, visibility: :public_record)
      .includes(:user, :company)
      .map do |item|
        timeline_entry(
          :curriculum,
          item,
          item.user,
          item.created_at,
          url: public_profile_path(profiles.fetch(item.user_id).slug),
          body: item.description
        )
      end
  end

  def discussion_entries(profiles_by_user_id)
    Discussion
      .visible_to_community
      .where(user_id: profiles_by_user_id.keys, anonymous: false)
      .includes(:user)
      .map do |item|
        timeline_entry(
          :discussion,
          item,
          item.user,
          item.created_at,
          url: discussion_path(item),
          body: item.body
        )
      end
  end

  def event_entries(followed_company_ids)
    Event
      .joins(:company)
      .merge(Company.active)
      .where(company_id: followed_company_ids, published: true, public: true)
      .includes(:company)
      .map do |item|
        timeline_entry(
          :event,
          item,
          item.company,
          item.created_at,
          url: event_details_path(item),
          body: item.description
        )
      end
  end

  def timeline_entry(type, item, source, published_at, url:, body:)
    { type: type, item: item, source: source, at: published_at, url: url, body: body }
  end
end
