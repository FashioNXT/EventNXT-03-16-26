class RenameRevenueToAmountInTicketSales < ActiveRecord::Migration[7.0]
  def change
    rename_column :ticket_sales, :revenue, :amount
  end
end
