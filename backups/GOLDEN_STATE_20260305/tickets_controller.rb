# frozen_string_literal: true

# class method for ticket controller
class TicketsController < ApplicationController
  def new; end

  # The action for the secure RSVP handshake
  def book_seats
    # Find the guest using the unique hex token from the URL
    @guest = Guest.find_by(rsvp_link: params[:rsvp_link])

    if @guest
      @event = @guest.event
      # This looks for: app/views/tickets/book_seats.html.erb
      render :book_seats 
    else
      redirect_to root_path, alert: "Invalid RSVP link. Please contact support."
    end
  end

  # Handles the 'Confirm My Attendance' button submission
  def create
    @guest = Guest.find_by(id: params[:guest_id])
    
    if @guest && @guest.update(commited_seats: params[:seats_claimed])
      respond_to do |format|
        # If you have a create.js.erb, it will run. 
        # Otherwise, it redirects with a success message.
        format.js { head :ok } 
        format.html { redirect_to root_path, notice: "Thank you! You have successfully claimed #{params[:seats_claimed]} seats." }
      end
    else
      respond_to do |format|
        format.html { redirect_to root_path, alert: "There was an error processing your RSVP." }
        format.js { head :unprocessable_entity }
      end
    end
  end
end