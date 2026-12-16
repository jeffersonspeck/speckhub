class Message < ApplicationRecord
  belongs_to :sender, class_name: "User"
  belongs_to :recipient, class_name: "User"

  validates :body, presence: true, length: { maximum: 2000 }
  validate :recipient_must_differ_from_sender

  scope :unread, -> { where(read_at: nil) }
  scope :recent, -> { order(created_at: :desc) }

  after_create_commit :notify_recipient

  def read?
    read_at.present?
  end

  def mark_as_read!
    update_column(:read_at, Time.current) unless read?
  end

  private

  def recipient_must_differ_from_sender
    errors.add(:recipient_id, :invalid) if sender_id.present? && sender_id == recipient_id
  end

  def notify_recipient
    Notification.create!(
      user: recipient,
      actor: sender,
      notifiable: self,
      kind: "direct_message",
      title: I18n.t("notifications.direct_message.title", name: sender.name),
      body_excerpt: Notification.plain_excerpt(body),
      url: Rails.application.routes.url_helpers.messages_path
    )
  end
end
