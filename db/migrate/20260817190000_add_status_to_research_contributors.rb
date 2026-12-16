class AddStatusToResearchContributors < ActiveRecord::Migration[7.2]
  def change
    add_column :research_contributors, :status, :integer, null: false, default: 1
  end
end
