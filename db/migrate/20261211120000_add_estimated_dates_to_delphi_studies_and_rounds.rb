class AddEstimatedDatesToDelphiStudiesAndRounds < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_studies, :estimated_start_date, :date
    add_column :delphi_studies, :estimated_end_date, :date
    add_column :delphi_rounds, :estimated_start_date, :date
    add_column :delphi_rounds, :estimated_end_date, :date
  end
end
