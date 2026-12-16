# Calls inside an event or journal: CSBC takes no papers itself, the events held within it
# do; a journal opens special issues. A call is a radar item of its own, with its own
# deadlines, links, templates and research, that belongs to a main item (one level only).
module RadarCalls
  extend ActiveSupport::Concern

  included do
    belongs_to :parent, class_name: "RadarItem", optional: true, inverse_of: :calls
    has_many :calls, class_name: "RadarItem", foreign_key: :parent_id, dependent: :destroy, inverse_of: :parent

    before_validation { self.kind = parent.kind if parent }
    validate :parent_can_hold_calls
    after_update :update_calls_kind, if: :saved_change_to_kind?

    scope :main, -> { where(parent_id: nil) }
  end

  def call?
    parent.present?
  end

  def full_name
    call? ? "#{parent.name} › #{name}" : name
  end

  # A call takes place during its event unless it has days of its own.
  def takes_place
    source = inherits_dates? ? parent : self
    [source.starts_on, source.ends_on]
  end

  def inherits_dates?
    call? && kind_event? && starts_on.nil? && ends_on.nil?
  end

  private

  def parent_can_hold_calls
    return unless parent

    same_radar = company_id ? parent.company_id == company_id : parent.company_id.nil? && parent.user_id == user_id
    errors.add(:parent_id, :invalid) if !same_radar || parent.parent_id || parent.id == id || (persisted? && calls.exists?)
  end

  def update_calls_kind
    self.class.where(parent_id: id).each(&:save!)
  end
end
