class Guest < ApplicationRecord
  belongs_to :event
  
  # Using ::Guest (top-level) prevents Rails from looking inside the Event module
  has_many :referred_guests, class_name: '::Guest', foreign_key: 'referrer_id'
  belongs_to :referrer, class_name: '::Guest', optional: true

  after_initialize :generate_rsvp_token, if: :new_record?
  before_save :normalize_seating_data

  validates :first_name, :last_name, :email, presence: true
  validates :alloted_seats, :commited_seats, numericality: { only_integer: true }, allow_nil: true

  private

  def generate_rsvp_token
    self.rsvp_link ||= SecureRandom.urlsafe_base64
  end

  def normalize_seating_data
    self.section = section.to_s.strip.titleize if section.present?
    self.category = category.to_s.strip.upcase if category.present?
  end
end