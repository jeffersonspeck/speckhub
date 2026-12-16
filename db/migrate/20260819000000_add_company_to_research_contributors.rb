class AddCompanyToResearchContributors < ActiveRecord::Migration[8.1]
  def change
    add_reference :research_contributors, :company, foreign_key: true
  end
end
