class JourneysController < ApplicationController
  def show
    @profile = current_user.journey_profile || current_user.build_journey_profile
    @research_projects = current_user.research_projects.prioritized.limit(5)
    @curriculum_items = current_user.curriculum_items.prioritized.limit(5)
    @categories = current_user.journey_categories
    @eligible_participants = eligible_participants.limit(5)
  end

  private

  def eligible_participants
    current_user.event_participants
      .where(approved: true)
      .includes(event: %i[company certificates])
      .where.not(id: current_user.curriculum_items.where.not(source_event_participant_id: nil).select(:source_event_participant_id))
      .order(updated_at: :desc)
  end
end
