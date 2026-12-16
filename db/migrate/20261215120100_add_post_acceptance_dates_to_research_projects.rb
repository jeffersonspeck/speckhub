class AddPostAcceptanceDatesToResearchProjects < ActiveRecord::Migration[8.1]
  def change
    add_column :research_projects, :camera_ready_on, :date
    add_column :research_projects, :presentation_on, :date
  end
end
