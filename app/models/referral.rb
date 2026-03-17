class Referral < ApplicationRecord
  belongs_to :event
  # This line allows the record to save even if guest_id is missing
  belongs_to :guest, optional: true

  validates :email, presence: true
  validates :ref_code, presence: true, uniqueness: { scope: :event_id }
end
