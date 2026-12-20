# Reading vs. acting on a research and what lives inside it (Delphi, reading circles).
# Owners and accepted contributors of the research act on it; people linked only to its
# parent project (e.g. a co-advisor of the doctorate) read everything but change nothing.
module ResearchProjectAccess
  extend ActiveSupport::Concern

  included do
    helper_method :research_project_editable?
  end

  private

  def find_readable_research_project(id)
    ResearchProject.readable_by(current_user).find(id)
  end

  def find_editable_research_project(id)
    ResearchProject.owned_or_contributed_by(current_user).find(id)
  end

  def research_project_editable?
    return false unless @research_project

    unless defined?(@research_project_editable)
      @research_project_editable = ResearchProject.owned_or_contributed_by(current_user).exists?(@research_project.id)
    end
    @research_project_editable
  end
end
