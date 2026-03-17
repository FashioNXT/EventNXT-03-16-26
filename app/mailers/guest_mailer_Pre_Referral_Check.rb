class GuestMailer < ApplicationMailer
  def invitation_email(guest, template, event)
    @guest = guest
    @event = event
    @rsvp_url = book_seats_url(rsvp_link: @guest.rsvp_link)
    mail(to: @guest.email, subject: "Invitation for #{@event.title}")
  end

  def referral_invitation(referrer, friend_email, event)
    @referrer = referrer
    @event = event
    @referral_url = "http://localhost:3002/book_seats/#{@referrer.rsvp_link}"
    mail(to: friend_email, subject: "You have been invited to #{@event.title} by #{@referrer.first_name}")
  end
end
