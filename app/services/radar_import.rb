# Brings a public item to someone's radar. The copy is theirs to edit and keeps the
# identity of the original, so both are known to be the same event or journal.
class RadarImport
  DETAILS = %w[kind name acronym year impact url starts_on ends_on].freeze
  CALL_DETAILS = %w[submission_url template_url submission_on notification_on camera_ready_on].freeze

  def initialize(user, item)
    @user = user
    @item = item
  end

  def call
    RadarItem.transaction do
      @user.lock!
      RadarItem.on_radar_of(@user).find_by(identity_key: @item.identity_key) || follow || copy(@item, parent: parent)
    end
  end

  private

  # Members already have access to the original, which the institution keeps up to date.
  def follow
    return unless @item.company_id.in?(@user.radar_company_ids)

    @user.radar_subscriptions.create!(radar_item: @item)
    @item
  end

  def parent
    source = @item.parent
    return unless source

    @user.radar_items.main.find_by(identity_key: source.identity_key) || copy(source)
  end

  # The event of a public call may not be public itself: then only what identifies it and
  # tells when it takes place comes along.
  def copy(source, parent: nil)
    fields = source.shared_publicly? ? DETAILS + CALL_DETAILS : DETAILS
    record = @user.radar_items.new(source.attributes.slice(*fields).merge(parent: parent, identity_key: source.identity_key))
    record.image.attach(source.image.blob) if source.image.attached?
    record.templates.attach(source.templates.map(&:blob)) if source.shared_publicly? && source.templates.attached?
    record.save!
    record
  end
end
