class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :import_box_office]

  def show
    @ticket_sales = @event.ticket_sales.order(created_at: :desc)
    @guests = @event.guests
    @seats = @event.seats
    
    # Restoring @seating_summary for line #50
    @seating_summary = @event.seats.group(:section, :category).count.map do |(section, category), count|
      { section: section, category: category, count: count }
    end

    # Restoring @action_options for line #68
    # If you have specific templates, this usually maps them. 
    # Providing a safe default list to stop the crash:
    @action_options = [["Send Invitations", "send_invitations"], ["Follow Up", "follow_up"]]
    # If your app has a template model, uncomment below:
    # @action_options += EmailTemplate.all.map { |t| [t.name, t.id] }
  end

  def import_box_office
    file = params[:file]
    return redirect_to @event, alert: "Please upload a file" unless file

    spreadsheet = Roo::Spreadsheet.open(file.path)
    header_row = 2 
    headers = spreadsheet.row(header_row).map(&:to_s)

    email_idx = headers.index { |h| h =~ /email/i }
    cat_idx = headers.index { |h| h =~ /category/i } || headers.index { |h| h =~ /ticket type/i }
    qty_idx = headers.index { |h| h =~ /number of tickets/i } || headers.index { |h| h =~ /qty/i }
    rev_idx = headers.index { |h| h =~ /order total/i } || headers.index { |h| h =~ /revenue/i }

    count = 0
    ((header_row + 1)..spreadsheet.last_row).each do |i|
      row = spreadsheet.row(i)
      next if row[email_idx].blank?

      @event.ticket_sales.create!(
        email: row[email_idx],
        category: row[cat_idx],
        quantity: row[qty_idx].to_i,
        revenue: row[rev_idx].to_s.gsub(/[$,]/, '').to_f,
        purchase_date: Time.current
      )
      count += 1
    end

    redirect_to @event, notice: "Successfully imported #{count} sales records."
  end

  private
  def set_event; @event = Event.find(params[:id]); end
end
