class AddReferredByIdToGuests < ActiveRecord::Migration[7.0]
  def change
    add_column :guests, :referred_by_id, :integer
  end
end
