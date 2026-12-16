class MigrateResearchCoauthorsToContributors < ActiveRecord::Migration[8.1]
  class LegacyResearchProject < ActiveRecord::Base
    self.table_name = "research_projects"
  end

  class LegacyResearchContributor < ActiveRecord::Base
    self.table_name = "research_contributors"
  end

  def up
    LegacyResearchProject.reset_column_information
    LegacyResearchContributor.reset_column_information

    LegacyResearchProject.where.not(coauthors: [nil, ""]).find_each do |research|
      existing_names = LegacyResearchContributor
        .where(contributable_type: "ResearchProject", contributable_id: research.id)
        .pluck(:name)
        .map { |name| name.to_s.downcase }

      split_names(research.coauthors).each_with_index do |name, index|
        next if existing_names.include?(name.downcase)

        LegacyResearchContributor.create!(
          contributable_type: "ResearchProject",
          contributable_id: research.id,
          name: name,
          contribution_role: "Coautor",
          position: index,
          created_at: Time.current,
          updated_at: Time.current
        )
        existing_names << name.downcase
      end
    end

    remove_column :research_projects, :coauthors, :text
  end

  def down
    add_column :research_projects, :coauthors, :text
    LegacyResearchProject.reset_column_information

    LegacyResearchProject.find_each do |research|
      names = LegacyResearchContributor
        .where(contributable_type: "ResearchProject", contributable_id: research.id, contribution_role: "Coautor")
        .order(:position, :id)
        .pluck(:name)
      research.update_columns(coauthors: names.join("; ")) if names.any?
    end
  end

  private

  def split_names(value)
    value.to_s.split(/\r?\n|;|\|/).map(&:strip).reject(&:blank?).uniq(&:downcase)
  end
end
