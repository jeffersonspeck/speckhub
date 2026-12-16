class AddTermsNotificationsToUser < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :accepted_terms, :boolean, default: true
    add_column :users, :accepted_date, :datetime, default: Time.now
    add_column :users, :receive_news, :boolean, default: true
    add_column :users, :receive_course_alerts, :boolean, default: true
  end
end
