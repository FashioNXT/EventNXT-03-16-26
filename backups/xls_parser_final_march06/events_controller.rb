class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :import_box_office]

  def show
    @ticket_sales = @event.ticket_sales.order(created_at: :desc)
    @guests = @event.guests
    @seats = @event.seats
    @seating_summary = @event.seats.group(:section, :category).count.map { |(s, c), count| { section: s, category: c, count: count } }
    @action_options = [["Send Invitations", "send_invitations"], ["Follow Up", "follow_up"]]
    @referral_data = @event.respond_to?(:referrals) ? @event.referrals : []
  end

  def import_box_office
    file = params[:file]
    unless file && (file.original_filename.end_with?('.xlsx') || file.original_filename.end_with?('.xls'))
      return redirect_to @event, alert: "Please upload a valid Excel file."
    end

    begin
      spreadsheet = Roo::Spreadsheet.open(file.path)
      sheet = spreadsheet.sheet(0)
      
      # Step 1: Find Header Row (searching for "Email")
      header_row_index = nil
      (1..10).each do |i|
        if sheet.row(i).join(' ').downcase.include?('email')
          header_row_index = i
          break
        end
      end
      
      return redirect_to @event, alert: "Could not find header row in Excel file." unless header_row_index

      headers = sheet.row(header_row_index).map(&:to_s).map(&:strip).map(&:downcase)
      
      # Step 2: Map Columns
      email_idx = headers.index { |h| h.include?('email') }
      cat_idx   = headers.index { |h| h.include?('category') || h.include?('type') }
      qty_idx   = headers.index { |h| h.include?('number of tickets') || h.include?('qty') }
      rev_idx   = headers.index { |h| h.include?('order total') || h.include?('revenue') || h.include?('total') }
      date_idx  = headers.index { |h| h.include?('order date') || h.include?('date') }

      count = 0
      ((header_row_index + 1)..sheet.last_row).each do |i|
        row = sheet.row(i)
        next if row[email_idx].blank?

        # Clean revenue (handles "$509.00" or "509")
        raw_revenue = row[rev_idx].to_s.gsub(/[^\d\.]/, '')
        
        @event.ticket_sales.create!(
          email: row[email_idx].to_s.strip,
          category: row[cat_idx].to_s.strip,
          quantity: row[qty_idx].to_i,
          revenue: raw_revenue.to_f,
          purchase_date: row[date_idx] || Time.current
        )
        count += 1
      end

      redirect_to @event, notice: "Successfully imported #{count} records."
    rescue => e
      redirect_to @event, alert: "Error: #{e.message}"
    end
  end

  private
  def set_event; @event = Event.find(params[:id]); end
end
