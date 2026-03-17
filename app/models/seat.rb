class Seat < ApplicationRecord
  belongs_to :event
  
  # Safe Box: Prevent duplicate categories in the same event
  validates :category, presence: true, uniqueness: { scope: :event_id, message: "already exists for this event" }
  validates :total_count, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
