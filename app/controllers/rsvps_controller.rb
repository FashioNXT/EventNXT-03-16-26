class RsvpsController < ApplicationController
  skip_before_action :authenticate_user!
  layout 'application'

  def show
    @guest = Guest.find_by(rsvp_link: params[:id]) || Guest.find_by(id: params[:id])
    @event = @guest&.event
    render plain: "Guest not found", status: :not_found unless @guest
  end

  def attending
    @guest = Guest.find_by(rsvp_link: params[:id]) || Guest.find_by(id: params[:id])
    
    # Try every possible way the form might be sending this number
    seats = params[:commited_seats] || params[:guest_commited] || (params[:guest] && params[:guest][:commited_seats]) || 0
    seats = seats.to_i

    if @guest
      # Force update the database directly
      @guest.update_columns(status: 'Confirmed', commited_seats: seats, guest_commited: seats)
      
      # LOUD DEBUG: Look at your terminal running the rails server to see this:
      puts "------------------------------------------"
      puts "RSVP DEBUG: Received Seats: #{seats}"
      puts "ALL PARAMS: #{params.inspect}"
      puts "------------------------------------------"

      redirect_to rsvp_landing_path(params[:id]), notice: "Confirmed! We have you down for #{seats} seats."
    end
  end

  def not_attending
    @guest = Guest.find_by(rsvp_link: params[:id]) || Guest.find_by(id: params[:id])
    if @guest&.update_columns(status: 'Declined', commited_seats: 0, guest_commited: 0)
      redirect_to rsvp_landing_path(params[:id]), notice: "Status updated to Not Attending."
    end
  end
end
