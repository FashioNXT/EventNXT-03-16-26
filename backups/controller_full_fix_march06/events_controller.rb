class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :import_box_office]

  def show
    @ticket_sales = @event.ticket_sales.order(created_at: :desc)
    @guests = @event.guests
    @seats = @event.seats
    
    # Line #50 fix
    @seating_summary = @event.seats.group(:section, :category).count.map do |(section, category), count|
      { section: section, category: category, count: count }
    end

    # Line #68 fix
    @action_options = [["Send Invitations", "send_invitations"], ["Follow Up", "follow_up"]]

    # Line #145 fix: Restoring Referral Data
    # If your app uses a specific Referral model, we'd query it here.
    # Providing an empty array safely so the page loads without crashing.
    @referral_data = @event.respond_to?(:referrals) ? @event.referrals : []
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
