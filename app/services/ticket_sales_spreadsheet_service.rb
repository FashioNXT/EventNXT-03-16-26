class TicketSalesSpreadsheetService
  def initialize(event)
    @event = event
  end

  def import_data
    spreadsheet_ticket_sales = []
    # Use the correct column name: event_box_office
    file_identifier = @event.event_box_office
    return [] if file_identifier.blank?

    file_path = Rails.root.join('public', 'uploads', 'event', 'event_box_office', @event.id.to_s, file_identifier).to_s
    return [] unless File.exist?(file_path)

    xlsx = Roo::Spreadsheet.open(file_path)
    sheet = xlsx.sheet(0)
    header_row_index = nil
    headers = []

    (1..10).each do |i|
      current_row = sheet.row(i).map(&:to_s).map(&:strip)
      if current_row.any? { |cell| cell =~ /Email/i }
        header_row_index = i
        headers = current_row
        break
      end
    end

    if header_row_index
      email_idx = headers.index { |h| h =~ /Email/i }
      ticket_idx = headers.index { |h| h =~ /Ticket|Qty|Quantity/i }
      price_idx = headers.index { |h| h =~ /Amount|Price|Cost|Total/i }
      cat_idx = headers.index { |h| h =~ /Category/i }
      sec_idx = headers.index { |h| h =~ /Section/i }
      date_idx = headers.index { |h| h =~ /Date|Time|Purchase/i }

      ((header_row_index + 1)..sheet.last_row).each do |i|
        row = sheet.row(i)
        email = row[email_idx].to_s.strip.downcase
        next if email.blank? || email == "email"

        spreadsheet_ticket_sales << {
          email: email,
          tickets: ticket_idx ? row[ticket_idx].to_i : 1,
          cost: price_idx ? row[price_idx].to_f : 0.0,
          category: cat_idx ? row[cat_idx].to_s.strip : "General",
          section: sec_idx ? row[sec_idx].to_s.strip : "N/A",
          purchase_date: date_idx ? row[date_idx].to_s : "Unknown"
        }
      end
    end
    spreadsheet_ticket_sales
  end
end
