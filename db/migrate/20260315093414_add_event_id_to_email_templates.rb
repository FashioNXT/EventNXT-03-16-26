class AddEventIdToEmailTemplates < ActiveRecord::Migration[7.0]
  def change
    add_reference :email_templates, :event, null: true, foreign_key: true
  end
end
