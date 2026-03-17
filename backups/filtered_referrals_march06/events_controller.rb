class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :import_box_office]

  def show
    @ticket_sales = @event.ticket_sales
    @guests = @event.guests
# 1. Find only the guests you manually added via the "Referral Reward" button
    influencers = @guests.where(is_referrer: true)
    
    # 2. Build the 8-column data by linking them to their referrals and sales
    @referral_data = influencers.flat_map do |inf|
      # Find everyone who was referred BY this influencer's email
      those_referred = @guests.where(referred_by: inf.email)
      
      those_referred.map do |ref_guest|
        # Check if the referred person actually bought a ticket in the Box Office data
        sale = @ticket_sales.find_by(email: ref_guest.email)
        
        {
          email: inf.email,                                # Column 1
          name: "#{inf.first_name} #{inf.last_name}",       # Column 2
          referred: ref_guest.email,                       # Column 3
          status: sale ? "Purchased" : "Pending",          # Column 4
          tickets: sale&.quantity || 0,                    # Column 5
          amount: sale&.revenue || 0.0                     # Column 6
        }
      end
    end
    
    # Standard view variables
    @seats = @event.seats
    @seating_summary = @event.seats.group(:section, :category).count.map { |(s, c), count| { section: s, category: c, count: count } }
    @action_options = [["Send Invitations", "send_invitations"]]
  end

  # ... (import_box_office method remains here)
  
  private
  def set_event; @event = Event.find(params[:id]); end
end
