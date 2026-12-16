class BackfillDelphiScaleLegendsForInProgressStudies < ActiveRecord::Migration[8.1]
  DEFAULT_LEGENDS_BY_SIZE = {
    3 => ["Discordo", "Neutro", "Concordo"],
    5 => ["Discordo totalmente", "Discordo", "Neutro", "Concordo", "Concordo totalmente"],
    7 => ["Discordo totalmente", "Discordo muito", "Discordo", "Neutro", "Concordo", "Concordo muito", "Concordo totalmente"]
  }.freeze

  def up
    DelphiStudy.reset_column_information

    DelphiStudy.where(status: DelphiStudy.statuses[:in_progress]).find_each do |study|
      next if study.scale_legends.present?

      values = (study.scale_min..study.scale_max).to_a
      labels = DEFAULT_LEGENDS_BY_SIZE[values.size]

      legends =
        if labels
          values.zip(labels).to_h { |value, label| [value.to_s, label] }
        else
          { values.first.to_s => "Discordo totalmente", values.last.to_s => "Concordo totalmente" }
        end

      study.update_column(:scale_legends, legends)
    end
  end

  def down
    DelphiStudy.where(status: DelphiStudy.statuses[:in_progress]).update_all(scale_legends: {})
  end
end
