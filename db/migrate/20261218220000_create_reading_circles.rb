# Reading circle ("roda de leitura"): the researcher shares a text with a group, each participant sends
# an analysis (text and attachments) through a personal hashed link, without signing in, and the
# researcher closes the circle with a conclusion. Linked to a research project, like Delphi studies.
class CreateReadingCircles < ActiveRecord::Migration[8.1]
  def change
    create_table :reading_circles do |t|
      t.references :research_project, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.text :conclusion
      t.integer :status, null: false, default: 0
      t.string :public_token, null: false
      t.boolean :open_link_enabled, null: false, default: false
      t.date :due_date
      t.datetime :closed_at
      t.timestamps
    end
    add_index :reading_circles, :public_token, unique: true

    create_table :reading_circle_participants do |t|
      t.references :reading_circle, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :name, null: false
      t.string :email
      t.string :token, null: false
      t.integer :source, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.datetime :invited_at
      t.datetime :submitted_at
      t.timestamps
    end
    add_index :reading_circle_participants, :token, unique: true
    add_index :reading_circle_participants, %i[reading_circle_id user_id], unique: true, where: "user_id IS NOT NULL"

    create_table :reading_circle_analyses do |t|
      t.references :reading_circle_participant, null: false, foreign_key: true, index: { unique: true }
      t.text :body
      t.timestamps
    end
  end
end
