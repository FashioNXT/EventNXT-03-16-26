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
        # Use extension_reflection: false to ignore strict MimeType checks
        spreadsheet = Roo::Spreadsheet.open(params[:file].path, extension: :xlsx)
        sheet = spreadsheet.sheet(0)
        
        header_row_index = nil
        (1..10).each do |i|
          row_vals = sheet.row(i).map(&:to_s).join(' ').downcase
          if row_vals.include?('email')
            header_row_index = i
            break
          end
        end

        if header_row_index
          headers = sheet.row(header_row_index).map(&:to_s).map(&:strip).map(&:downcase)
          e_idx = headers.index { |h| h.include?('email') }
          c_idx = headers.index { |h| h.include?('category') || h.include?('type') }
          q_idx = headers.index { |h| h.include?('number') || h.include?('qty') }
          r_idx = headers.index { |h| h.include?('order total') || h.include?('revenue') || h.include?('total') }

          count = 0
          ((header_row_index + 1)..sheet.last_row).each do |i|
            row = sheet.row(i)
            next if row[e_idx].blank?
            
            # Smart clean for John Holmes' $509
            rev = row[r_idx].to_s.gsub(/[^\d\.]/, '').to_f

            @event.ticket_sales.create!(
              email: row[e_idx].to_s.strip,
              category: row[c_idx].to_s.strip,
              quantity: row[q_idx].to_i,
              revenue: rev,
              purchase_date: Time.current
            )
            count += 1
          end
          redirect_to event_path(@event), notice: "Portal Synced: #{count} records imported."
        else
          redirect_to event_path(@event), alert: "Header detection failed. Please ensure Row 2 has 'Email'."
        end
      rescue => e
        redirect_to event_path(@event), alert: "Technical Error: #{e.message}"
      end
    else
      redirect_to event_path(@event), alert: "No file was uploaded."
    end
  end

  private
  def set_event; @event = Event.find(params[:id]); end
end
