class AddScaleLegendsToDelphiStudiesAndJudgmentQuestionToDelphiRounds < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_studies, :scale_legends, :jsonb, default: {}, null: false
    add_column :delphi_rounds, :judgment_question, :string
  end
end
