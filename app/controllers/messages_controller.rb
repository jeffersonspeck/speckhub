class MessagesController < ApplicationController
  def index
    @messages = current_user.received_messages.recent.includes(:sender)
    current_user.received_messages.unread.update_all(read_at: Time.current)
  end

  def create
    recipient = User.where(active: true).find(params[:message][:recipient_id])
    @message = current_user.sent_messages.new(recipient: recipient, body: params[:message][:body])

    if @message.save
      redirect_back fallback_location: messages_path, notice: t("messages.flashes.sent")
    else
      redirect_back fallback_location: messages_path, alert: @message.errors.full_messages.to_sentence
    end
  end
end
