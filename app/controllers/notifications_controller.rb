class NotificationsController < ApplicationController
  before_action :set_notification, only: :show

  def show
    @notification.mark_as_read!
    redirect_to @notification.url
  end

  def mark_all_as_read
    current_user.notifications.unread.update_all(read_at: Time.current)
    redirect_back fallback_location: painel_path
  end

  private

  def set_notification
    @notification = current_user.notifications.find(params[:id])
  end
end
