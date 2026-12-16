class AddFieldsToEvent < ActiveRecord::Migration[7.2]
  def change
    add_column :events, :value, :decimal, default: 0.0
    add_column :events, :public, :boolean, default: false
    add_column :events, :done, :boolean, default: false
    add_column :events, :individual_certificate, :boolean, default: false
    add_column :events, :child, :boolean, default: false
    add_column :events, :user_authenticated, :boolean, default: true
    add_column :events, :multiple, :boolean, default: false
  end
end
