class ForceAddLedgerColumns < ActiveRecord::Migration[7.0]
  def change
    # List of all columns we need for the ledger
    columns = {
      referrer_name: :string,
      referrer_email: :string,
      referred_friend_name: :string,
      status: :string,
      tickets: :integer,
      total_amount: :decimal,
      reward_input: :float,
      reward_earned: :decimal,
      transaction_date: :datetime,
      click_time: :datetime,
      reward_type: :string
    }

    columns.each do |column_name, type|
      unless column_exists?(:referrals, column_name)
        add_column :referrals, column_name, type
      end
    end
  end
end