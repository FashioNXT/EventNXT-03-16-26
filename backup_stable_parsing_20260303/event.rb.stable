class Event < ApplicationRecord
  mount_uploader :event_avatar, AvatarUploader
  mount_uploader :event_box_office, SpreadsheetUploader
  
  belongs_to :user
  has_many :seats, dependent: :destroy
  has_many :guests, dependent: :destroy
  has_many :email_services, dependent: :destroy
  has_many :referrals, dependent: :destroy

  # The method your controller is explicitly calling in 'update'
  def process_box_office_file(path)
    # We leave this as a success hook; parsing happens in 'show'
    true
  end

  def calculate_seating_summary(ticket_sales = [])
    seating_summary = []
    ticket_summary = Hash.new { |hash, key| hash[key] = { tickets_sold: 0 } }
    
    ticket_sales.each do |sale|
      key = [sale[:category], sale[:section]]
      ticket_summary[key][:tickets_sold] += sale[:tickets].to_i
    end

    self.seats.each do |seat|
      guests_in_cat = self.guests.where(category: seat.category, section: seat.section)
      commited = guests_in_cat.sum(:commited_seats) || 0
      sold = ticket_summary[[seat.category, seat.section]][:tickets_sold]
      
      seating_summary << {
        category: seat.category, 
        section: seat.section,
        total_seats: seat.total_count || 0,
        commited_seats: commited, 
        tickets_sold: sold,
        remaining_seats: (seat.total_count || 0) - (sold + commited)
      }
    end
    seating_summary
  end

  def update_referral_data(ticket_sales = [])
    self.referrals.each do |ref|
      sales = ticket_sales.select { |s| s[:email].to_s.downcase == ref.referred.to_s.downcase }
      if sales.any?
        ref.update(status: true, tickets: sales.sum { |s| s[:tickets] }, amount: sales.sum { |s| s[:cost] })
      end
    end
    self.referrals
  end
end
