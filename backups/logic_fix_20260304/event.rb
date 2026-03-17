class Event < ApplicationRecord
  belongs_to :user
  has_many :guests, dependent: :destroy
  has_many :seats, dependent: :destroy
  
  # Logic hooks to prevent "undefined method" crashes in the Elite Portal
  def ticket_sales
    # If the table doesn't exist yet, return empty to prevent crash
    respond_to?(:ticket_items) ? ticket_items : [] 
  end

  def referral_data
    respond_to?(:referrals) ? referrals : []
  end
end
