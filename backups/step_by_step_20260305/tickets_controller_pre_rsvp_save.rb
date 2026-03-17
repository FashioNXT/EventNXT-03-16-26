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

  def create
    respond_to do |format|
      format.js { head :ok } # 对于 AJAX 请求，仅返回状态码 200
    end
  end
end