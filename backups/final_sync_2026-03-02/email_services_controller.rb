class EmailServicesController < ApplicationController
  def send_email
    @email_service = EmailService.find(params[:id])
    @guest = Guest.find(@email_service.guest_id)
    @event = @guest.event

    rsvp_url = book_seats_url(rsvp_link: @guest.rsvp_link, host: ENV['APP_URL'] || 'localhost:3002')
    referral_url = new_referral_url(random_code: @guest.rsvp_link, host: ENV['APP_URL'] || 'localhost:3002')

    updated_body = @email_service.body.gsub('PLACEHOLDER_LINK', referral_url)

    ApplicationMailer.send_email(
      @email_service.to, 
      @email_service.subject, 
      updated_body, 
      @event, 
      @guest, 
      rsvp_url, 
      referral_url
    ).deliver_now

    @email_service.update(sent_at: Time.current)
    redirect_to event_path(@event), notice: "Email successfully sent to #{@guest.email}!"
  end
end
