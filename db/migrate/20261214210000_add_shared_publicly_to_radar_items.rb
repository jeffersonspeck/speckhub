class AddSharedPubliclyToRadarItems < ActiveRecord::Migration[8.1]
  def change
    add_column :radar_items, :shared_publicly, :boolean, default: false, null: false
    add_index :radar_items, :created_at, where: "shared_publicly", name: "index_radar_items_on_created_at_when_shared"
  end
end
