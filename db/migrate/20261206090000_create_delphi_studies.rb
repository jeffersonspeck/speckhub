class CreateDelphiStudies < ActiveRecord::Migration[8.1]
  def change
    create_table :delphi_studies do |t|
      t.references :research_project, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.text :objective
      t.integer :variant, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.integer :consensus_threshold, null: false, default: 70
      t.integer :scale_min, null: false, default: 1
      t.integer :scale_max, null: false, default: 5
      t.integer :max_rounds
      t.text :stopping_criteria
      t.timestamps
    end
  end
end
