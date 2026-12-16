class AddBannerToEvent < ActiveRecord::Migration[7.2]
  def change
    add_column :events, :banner, :string
  end
end
