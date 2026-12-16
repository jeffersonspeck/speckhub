class AddPublicResultsToDelphiStudies < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_studies, :public_token, :string
    add_column :delphi_studies, :results_public, :boolean, null: false, default: false

    add_index :delphi_studies, :public_token, unique: true
  end
end
