class Event < ApplicationRecord
  belongs_to :company
  belongs_to :creator, class_name: "User", foreign_key: "created_by"
  has_many :event_events, foreign_key: "event_id", dependent: :destroy
  has_many :subevents, through: :event_events, source: :sub_event
  has_many :reverse_event_events, class_name: "EventEvent", foreign_key: "sub_event_id", dependent: :destroy
  has_many :parent_events, through: :reverse_event_events, source: :event
  has_many :event_participants, dependent: :destroy
  has_many :certificates, dependent: :destroy
  has_many :curriculum_items, dependent: :nullify

  validates :name, :start_date, :end_date, :venue_name, presence: true
  validates :files_text, presence: { message: "deve ser preenchido se precisar de arquivos" }, if: :need_files?
  validate :end_date_after_start_date

  geocoded_by :full_address
  after_validation :geocode, if: :address_changed?
  before_destroy :check_certificates_before_destroy
  before_destroy :destroy_subevents

  def full_address
    "#{address}, #{address_number}, #{neighborhood}, #{city}, #{province}, #{country}"
  end

  def subevents_json
    return "[]" if subevents.empty?

    subevents.map do |sub|
      {
        id: sub.id,
        name: sub.name,
        description: sub.description,
        speaker: sub.speaker,
        start_date: sub.start_date,
        end_date: sub.end_date,
        value: sub.value.to_s,
        venue_name: sub.venue_name,
        zip_code: sub.zip_code,
        address: sub.address,
        address_number: sub.address_number,
        address_obs: sub.address_obs,
        neighborhood: sub.neighborhood,
        city: sub.city,
        province: sub.province,
        country: sub.country,
        latitude: sub.latitude,
        longitude: sub.longitude,
        contact_email: sub.contact_email,
        contact_phone: sub.contact_phone,
        is_online: sub.is_online,
        online_link: sub.online_link,
        public: sub.public,
        multiple: sub.multiple,
        individual_certificate: sub.individual_certificate,
        total_hours: sub.total_hours,
        city_code: sub.city_code,
        created_by: created_by,
        company: company
      }
    end.to_json
  end

  def subevents_json=(json)
    subevents_data = JSON.parse(json.presence || "[]")

    subevents_data.each do |subevent_data|
      subevent_data["company_id"] = company_id
      subevent_data["created_by"] = created_by

      subevent = subevent_data["id"].present? ? subevents.find_by(id: subevent_data["id"]) : nil
      next if subevent

      new_subevent = Event.create!(subevent_data.except("id"))
      EventEvent.create!(event: self, sub_event: new_subevent)
    end
  end

  def subevent?
    reverse_event_events.exists?
  end

  alias_method :is_subevent, :subevent?
  alias_method :is_subevent?, :subevent?

  def event_master
    reverse_event_events.first
  end

  def open_for_registration?
    published? && !finished? && (end_date.blank? || end_date >= Time.current)
  end

  private

  def destroy_subevents
    subevents.each(&:destroy)
  end

  def check_certificates_before_destroy
    return unless certificates.exists?

    errors.add(:base, :certificates_exist)
    throw(:abort)
  end

  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?

    errors.add(:end_date, "deve ser após a data de início") if end_date <= start_date
  end
end
