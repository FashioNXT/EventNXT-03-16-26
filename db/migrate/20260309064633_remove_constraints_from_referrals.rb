class RemoveConstraintsFromReferrals < ActiveRecord::Migration[7.0]
  def change
    change_column_null :referrals, :email, true
    change_column_null :referrals, :name, true
  end
end