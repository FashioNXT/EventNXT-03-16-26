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
    unless file
      return redirect_to @event, alert: "No file detected."
    end

    begin
      puts "DEBUG: Opening file #{file.original_filename}"
      spreadsheet = Roo::Spreadsheet.open(file.path)
      sheet = spreadsheet.sheet(0)
      
      header_row_index = nil
      (1..10).each do |i|
        row_content = sheet.row(i).map(&:to_s).join(' ').downcase
        puts "DEBUG: Checking Row #{i}: #{row_content}"
        if row_content.include?('email')
          header_row_index = i
          puts "DEBUG: Found headers at Row #{i}"
          break
        end
      end
      
      unless header_row_index
        return redirect_to @event, alert: "Could not find 'Email' header in the first 10 rows."
      end

      headers = sheet.row(header_row_index).map(&:to_s).map(&:strip).map(&:downcase)
      email_idx = headers.index { |h| h.include?('email') }
      cat_idx   = headers.index { |h| h.include?('category') || h.include?('type') }
      qty_idx   = headers.index { |h| h.include?('number of tickets') || h.include?('qty') }
      rev_idx   = headers.index { |h| h.include?('order total') || h.include?('revenue') || h.include?('total') }

      puts "DEBUG: Mappings - Email: #{email_idx}, Qty: #{qty_idx}, Rev: #{rev_idx}"

      count = 0
      ((header_row_index + 1)..sheet.last_row).each do |i|
        row = sheet.row(i)
        next if row[email_idx].blank?

        raw_revenue = row[rev_idx].to_s.gsub(/[^\d\.]/, '')
        
        @event.ticket_sales.create!(
          email: row[email_idx].to_s.strip,
          category: row[cat_idx].to_s.strip,
          quantity: row[qty_idx].to_i,
          revenue: raw_revenue.to_f,
          purchase_date: Time.current
        )
        count += 1
      end

      redirect_to @event, notice: "Successfully imported #{count} records."
    rescue => e
      puts "DEBUG ERROR: #{e.message}"
      puts e.backtrace.first(5)
      redirect_to @event, alert: "Internal Error: #{e.message}"
    end
  end

  private
  def set_event; @event = Event.find(params[:id]); end
end
