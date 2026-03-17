class AddEventSiteUrlToEvents < ActiveRecord::Migration[7.0]
  def change
    add_column :events, :event_site_url, :string
  end
end
