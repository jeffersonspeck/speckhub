class AddTermsAcceptanceToDelphiParticipants < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_participants, :qualifications, :text
    add_column :delphi_participants, :terms_accepted_at, :datetime
  end
end
