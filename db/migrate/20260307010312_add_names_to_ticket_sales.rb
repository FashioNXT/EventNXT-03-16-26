class AddNamesToTicketSales < ActiveRecord::Migration[7.0]
  def change
    add_column :ticket_sales, :first_name, :string
    add_column :ticket_sales, :last_name, :string
  end
end
