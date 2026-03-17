  def send_email
    @guest = Guest.find(params[:guest_id])
    @template = EmailTemplate.find(params[:template_id])

    if request.post? && params[:commit] == "Send Email"
      # This is the actual delivery trigger
      EventMailer.with(guest: @guest, template: @template, event: @event).send_invitation.deliver_now
      redirect_to event_path(@event), notice: "Email sent to #{@guest.email}!"
    else
      # This just takes you to the preview page
      redirect_to edit_event_email_template_path(@event, @template, guest_id: @guest.id)
    end
  end
