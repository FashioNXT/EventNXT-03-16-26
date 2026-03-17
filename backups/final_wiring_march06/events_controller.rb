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
    if params[:file].present?
      begin
        spreadsheet = Roo::Spreadsheet.open(params[:file].path)
        sheet = spreadsheet.sheet(0)
        
        # Search for header row containing "Email"
        header_row_index = nil
        (1..10).each do |i|
          if sheet.row(i).join(' ').downcase.include?('email')
            header_row_index = i
            break
          end
        end

        if header_row_index
          headers = sheet.row(header_row_index).map(&:to_s).map(&:strip).map(&:downcase)
          email_idx = headers.index { |h| h.include?('email') }
          cat_idx   = headers.index { |h| h.include?('category') || h.include?('type') }
          qty_idx   = headers.index { |h| h.include?('number of tickets') || h.include?('qty') }
          rev_idx   = headers.index { |h| h.include?('order total') || h.include?('revenue') || h.include?('total') }

          count = 0
          ((header_row_index + 1)..sheet.last_row).each do |i|
            row = sheet.row(i)
            next if row[email_idx].blank?

            @event.ticket_sales.create!(
              email: row[email_idx].to_s.strip,
              category: row[cat_idx].to_s.strip,
              quantity: row[qty_idx].to_i,
              revenue: row[rev_idx].to_s.gsub(/[^\d\.]/, '').to_f,
              purchase_date: Time.current
            )
            count += 1
          end
          redirect_to @event, notice: "Successfully imported #{count} records."
        else
          redirect_to @event, alert: "Could not find 'Email' header in file."
        end
      rescue => e
        redirect_to @event, alert: "Error processing file: #{e.message}"
      end
    else
      redirect_to @event, alert: "No file selected."
    end
  end

  private
  def set_event; @event = Event.find(params[:id]); end
end
