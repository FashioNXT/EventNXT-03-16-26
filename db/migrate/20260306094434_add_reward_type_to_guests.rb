class AddRewardTypeToGuests < ActiveRecord::Migration[7.0]
  def change
    add_column :guests, :reward_type, :string
  end
end
