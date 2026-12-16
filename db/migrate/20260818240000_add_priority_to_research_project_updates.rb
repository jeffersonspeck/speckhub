class AddPriorityToResearchProjectUpdates < ActiveRecord::Migration[8.1]
  def change
    add_column :research_project_updates, :priority, :integer, default: 0, null: false
  end
end
