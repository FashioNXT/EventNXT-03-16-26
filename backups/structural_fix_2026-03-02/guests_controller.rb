class GuestsController < ApplicationController
  before_action :set_guest, only: [:send_email_invitation]

  def send_email_invitation
    @event = @guest.event
    email_service = EmailService.find_or_create_by!(guest_id: @guest.id, event_id: @event.id) do |es|
      es.to = @guest.email
      es.subject = "Invitation for #{@event.title}"
      es.body = "Hello #{@guest.first_name}, you are invited! RSVP here: PLACEHOLDER_LINK"
    end
    redirect_to send_email_email_service_path(email_service)
  end

  private

  def set_guest
    @guest = Guest.find(params[:id])
  end
end
