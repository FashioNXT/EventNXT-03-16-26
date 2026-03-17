class AddPurchaseDateToTicketSales < ActiveRecord::Migration[7.0]
  def change
    add_column :ticket_sales, :purchase_date, :datetime
  end
end
