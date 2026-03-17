class AddReferralTrackingToGuests < ActiveRecord::Migration[7.0]
  def change
    add_column :guests, :is_referrer, :boolean
    add_column :guests, :referral_status, :string
    add_column :guests, :tickets_purchased, :integer
    add_column :guests, :total_amount, :decimal
    add_column :guests, :reward_input, :string
    add_column :guests, :reward_earned, :string
  end
end
