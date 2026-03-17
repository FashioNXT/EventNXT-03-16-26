class Guest < ApplicationRecord
  belongs_to :event
  has_many :referrals, dependent: :destroy

  # Generate the unique RSVP link token before creating the guest
  before_create :generate_rsvp_link

  private

  def generate_rsvp_link
    self.rsvp_link = SecureRandom.hex(8) # Generates a 16-char unique string
  end
end
