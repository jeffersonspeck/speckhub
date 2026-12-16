class CreateEditorImages < ActiveRecord::Migration[8.1]
  def change
    create_table :editor_images do |t|
      t.references :user, foreign_key: { on_delete: :nullify }
      t.timestamps
    end
  end
end
