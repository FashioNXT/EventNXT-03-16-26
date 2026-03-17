class GuestMailer < ApplicationMailer
  def invitation_email(guest = nil, event = nil, template = nil)
    # If using .with(...), params takes priority. 
    # Otherwise, we use the arguments passed directly.
    @guest    = params[:guest]    || guest
    @event    = params[:event]    || event
    @template = params[:template] || template

    # SAFETY CHECK: If @event is accidentally a Template (due to controller argument order)
    # we swap them so the mailer doesn't crash.
    if @event.is_a?(EmailTemplate) && @template.is_a?(Event)
      temp = @event
      @event = @template
      @template = temp
    elsif @event.is_a?(EmailTemplate)
      # If @event is a template and template is nil, try to find the event via the guest
      @template = @event
      @event = @guest&.event
    end

    subject_line = @template&.respond_to?(:subject) ? @template.subject : "Invitation"
    
    mail(to: @guest.email, subject: "#{@event&.title}: #{subject_line}")
  end

  def referral_invite(guest = nil, event = nil)
    @guest = params[:guest] || guest
    @event = params[:event] || event
    mail(to: @guest.email, subject: "Refer friends to #{@event&.title} and earn rewards!")
  end
end