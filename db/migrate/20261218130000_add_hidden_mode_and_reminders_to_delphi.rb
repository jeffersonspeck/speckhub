# "Oculto ao pesquisador": answers of a round stay out of the researcher's sight until the round closes,
# so nobody can steer the panel while it answers. Rounds also remember when pending participants were last reminded.
class AddHiddenModeAndRemindersToDelphi < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_studies, :hidden_from_researcher, :boolean, null: false, default: false
    add_column :delphi_rounds, :last_reminder_sent_at, :datetime
    add_column :delphi_rounds, :last_reminder_count, :integer
  end
end
