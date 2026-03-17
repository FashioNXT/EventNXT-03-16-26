class EventMailer < ApplicationMailer
  def referred_person_email
    @event = params[:event]
    @template = params[:template]
    
    # Fallback to find the template if the controller passed nil
    @template ||= EmailTemplate.where("name LIKE ?", "%Referred Person%").first
    
    # If it's STILL nil, use any template so it doesn't crash, but you'll know it's wrong
    @template ||= EmailTemplate.first

    service = EmailRendererService.new(
      @template, 
      params[:referrer], 
      @event, 
      params[:friend_name]
    )

    @subject = service.render_subject
    @body = service.render_body

    mail(to: params[:recipient_email], subject: @subject) do |format|
      format.html { render inline: @body }
    end
  end
end
