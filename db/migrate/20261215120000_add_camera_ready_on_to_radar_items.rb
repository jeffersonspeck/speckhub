class AddCameraReadyOnToRadarItems < ActiveRecord::Migration[8.1]
  def change
    add_column :radar_items, :camera_ready_on, :date
  end
end
