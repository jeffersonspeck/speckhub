class CreateDelphiParticipants < ActiveRecord::Migration[8.1]
  def change
    create_table :delphi_participants do |t|
      t.references :delphi_study, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.string :token, null: false
      t.integer :status, null: false, default: 0
      t.datetime :invited_at
      t.datetime :last_responded_at
      t.timestamps
    end

    add_index :delphi_participants, :token, unique: true
    add_index :delphi_participants, %i[delphi_study_id user_id], unique: true, where: "user_id IS NOT NULL"
  end
end
