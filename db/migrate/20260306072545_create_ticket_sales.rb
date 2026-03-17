class CreateTicketSales < ActiveRecord::Migration[7.0]
  def change
    create_table :ticket_sales do |t|
      t.references :event, null: false, foreign_key: true
      t.string :email
      t.string :category
      t.string :section
      t.integer :quantity
      t.decimal :revenue
      t.datetime :purchase_date

      t.timestamps
    end
  end
end
