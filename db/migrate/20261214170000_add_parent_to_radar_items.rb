class AddParentToRadarItems < ActiveRecord::Migration[8.1]
  def change
    add_reference :radar_items, :parent, foreign_key: { to_table: :radar_items }
  end
end
