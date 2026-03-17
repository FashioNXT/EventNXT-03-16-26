class RenameClickTimeToClickedAtInReferrals < ActiveRecord::Migration[7.0]
  def change
    rename_column :referrals, :click_time, :clicked_at
  end
end