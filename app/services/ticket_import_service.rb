class TicketImportService
  require 'roo'

  def self.import(file, event)
    begin
      # 1. Reset calculation columns but KEEP clicked_at and identity data
      event.ticket_sales.destroy_all
      event.referrals.update_all(amount: 0, tickets: 0, reward_earned: 0, status: "Active")

      spreadsheet = open_spreadsheet(file)
      header, header_row_index = find_best_header(spreadsheet)
      
      return { success: false, message: "Could not find a valid header row." } unless header

      count = 0
      ((header_row_index + 1)..spreadsheet.last_row).each do |i|
        row_data = spreadsheet.row(i)
        next if row_data.all?(&:blank?)
        
        row = Hash[[header, row_data].transpose]
        process_row(row, event)
        count += 1
      end
      { success: true, count: count }
    rescue => e
      { success: false, message: "Import Error: #{e.message}" }
    end
  end

  private

  def self.open_spreadsheet(file)
    case File.extname(file.original_filename).downcase
    when ".csv"  then Roo::CSV.new(file.path)
    when ".xlsx" then Roo::Excelx.new(file.path)
    else raise "Unsupported format. Use CSV or XLSX."
    end
  end

  def self.find_best_header(spreadsheet)
    best_row, best_index, highest_score = nil, nil, 0
    target_keywords = [/email/i, /name/i, /qty/i, /amount/i, /section/i, /category/i, /timestamp/i, /first.*name/i, /last.*name/i]

    (1..20).each do |i|
      row = spreadsheet.row(i).map(&:to_s)
      current_score = target_keywords.count { |kw| row.any? { |cell| cell.match?(kw) } }

      if current_score > highest_score && current_score >= 2
        highest_score, best_row, best_index = current_score, row.map(&:strip), i
      end
    end
    [best_row, best_index]
  end

  def self.process_row(row, event)
    email = val(row, /email/i)&.strip&.downcase
    return if email.blank?

    sale = TicketSale.create!(
      event_id: event.id, 
      email: email, 
      quantity: (val(row, /qty/i) || 1).to_i,
      amount: val(row, /amount/i).to_f,
      section: val(row, /section/i),
      category: val(row, /category/i),
      purchase_date: parse_date(val(row, /timestamp/i))
    )

    guest = event.guests.find_or_initialize_by(email: email)
    fn = val(row, /first.*name/i)
    ln = val(row, /last.*name/i)
    
    if fn.present? || ln.present?
      guest.first_name = fn if fn.present?
      guest.last_name = ln if ln.present?
    else
      full_name = val(row, /name/i) || email.split('@').first
      guest.first_name = full_name.split(' ').first
      guest.last_name = full_name.split(' ').size > 1 ? full_name.split(' ').last : "Buyer"
    end

    guest.section = sale.section
    guest.category = sale.category || "General"
    guest.save!

    update_referral_ledger(event, email, sale)
  end

  def self.val(row, regex)
    pair = row.find { |k, v| k.to_s.match?(regex) }
    pair ? pair.last : nil
  end

  def self.parse_date(raw)
    raw.is_a?(Time) || raw.is_a?(DateTime) ? raw : (Time.parse(raw.to_s) rescue Time.current)
  end

  def self.update_referral_ledger(event, email, sale)
    # MONOPOLY CHECK: Ticket Timestamp must be AFTER First Click Timestamp
    winner = event.referrals.where(email: email)
                           .where("clicked_at <= ?", sale.purchase_date)
                           .order(clicked_at: :asc)
                           .first
    if winner
      new_amount = (winner.amount || 0) + sale.amount
      new_tickets = (winner.tickets || 0) + sale.quantity
      
      earned = if winner.reward_method == 'percent'
                 new_amount * ((winner.reward_input || 0) / 100.0)
               else
                 new_tickets * (winner.reward_input || 0)
               end

      winner.update(
        status: "Converted", 
        amount: new_amount, 
        tickets: new_tickets,
        reward_earned: earned
      )
    end
  end
end
