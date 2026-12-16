class AddInstitutionsAndIdentityToRadar < ActiveRecord::Migration[8.1]
  def up
    # Items of an institution outlive the account of whoever registered them.
    change_column_null :radar_items, :user_id, true

    change_table :radar_items do |t|
      t.references :company, foreign_key: true
      t.string :acronym
      t.integer :year
      t.string :acronym_key
      t.string :url_key
      t.integer :identity_year
      t.uuid :identity_key
    end
    add_index :radar_items, :identity_key
    add_index :radar_items, %i[identity_year acronym_key]
    add_index :radar_items, %i[identity_year url_key]

    create_table :radar_subscriptions do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.references :radar_item, null: false, foreign_key: true

      t.timestamps
    end
    add_index :radar_subscriptions, %i[user_id radar_item_id], unique: true

    RadarItem.reset_column_information
    RadarItem.find_each { |item| item.save!(validate: false) }
    change_column_null :radar_items, :identity_key, false

    # Existing roles have no row for the new routine, which would deny it.
    CompanyRole.find_each { |role| CompanyRolePermission.ensure_defaults_for!(role) }
  end

  def down
    CompanyRolePermission.where(routine: "radar").delete_all
    drop_table :radar_subscriptions
    RadarItemLink.where(radar_item_id: RadarItem.where.not(company_id: nil).select(:id)).delete_all
    RadarItem.where.not(company_id: nil).delete_all
    remove_columns :radar_items, :acronym, :year, :acronym_key, :url_key, :identity_year, :identity_key
    remove_reference :radar_items, :company, foreign_key: true
    change_column_null :radar_items, :user_id, false
  end
end
