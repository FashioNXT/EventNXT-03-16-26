class GuestMailer < ActionMailer::Base
  default from: 'fashionxtllc@gmail.com'

  def custom_email
    @template = params[:template]
    @guest = params[:guest]
    @event = params[:event]
    @referral = params[:referral]
    @base_url = params[:base_url]

    # Use the EmailRendererService just like the controller does
    renderer = EmailRendererService.new(@template, @referral || @guest, @event, nil, @base_url)
    
    mail(
      to: @referral&.email || @guest&.email,
      subject: renderer.render_subject
    ) do |format|
      format.html { render html: renderer.render_body.html_safe }
    end
  end

  def invitation_email(guest, email, event)
    @guest = guest
    @event = event
    mail(to: email, subject: "You are invited to #{@event.title}")
  end
end
