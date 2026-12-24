class Restaurant < ApplicationRecord
  PRICE_LEVELS = %w[Free $ $$ $$$ $$$$].freeze
  LINKS = %i[image website google_maps_url yelp_url].freeze

  has_many :visits, dependent: :destroy
  has_many :users, through: :visits
  has_one_attached :photo

  attribute :remove_photo, :boolean, default: false

  normalizes :name, :address, with: ->(value) { value.strip }
  normalizes :cuisine, :phone, :price_level, *LINKS, with: ->(value) { value.strip.presence }

  validates :name, presence: true, length: { maximum: 200 }
  validates :address, presence: true, length: { maximum: 500 }
  validates :cuisine, length: { maximum: 100 }
  validates :phone, length: { maximum: 50 }
  validates :price_level, inclusion: { in: PRICE_LEVELS }, allow_nil: true
  validates(*LINKS, length: { maximum: 2000 }, http_url: true, allow_nil: true)
  validates :opening_hours, length: { maximum: 20, message: "can have at most 20 lines" }
  validate :not_already_listed, on: :create
  validate { errors.add(:photo, @photo_error) if @photo_error }

  before_validation { self.photo = nil if remove_photo && !attachment_changes.key?("photo") }

  scope :by_visits, -> {
    joins(:visits)
      .group("restaurants.id")
      .select("restaurants.*, COUNT(visits.id) as visit_count, COUNT(DISTINCT visits.user_id) as visitor_count")
      .order("visit_count DESC, restaurants.name")
  }

  # Records loaded through by_visits already carry their counts
  def total_visits
    has_attribute?(:visit_count) ? self[:visit_count] : visits.count
  end

  def unique_visitors
    has_attribute?(:visitor_count) ? self[:visitor_count] : visits.distinct.count(:user_id)
  end

  def last_visit_date
    visits.maximum(:visit_date)
  end

  def photo_upload=(file)
    return if file.blank?

    upload = PhotoUpload.new(file)
    @photo_error = upload.error
    self.photo = upload.attachable unless @photo_error
  end

  # Edited in the form as one line per day
  def opening_hours_text
    opening_hours.join("\n")
  end

  def opening_hours_text=(text)
    self.opening_hours = text.to_s.lines.map(&:strip).compact_blank
  end

  private

  def not_already_listed
    return if name.blank? || address.blank?

    if Restaurant.exists?([ "LOWER(name) = LOWER(?) AND LOWER(address) = LOWER(?)", name, address ])
      errors.add(:base, "This restaurant is already listed")
    end
  end
end
