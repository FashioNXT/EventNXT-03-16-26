path = 'app/controllers/email_services_controller.rb'
if File.exist?(path)
  content = File.read(path)
  
  # Update the 'new' action to handle guest selection
  new_logic = <<-RUBY
  def new
    @email_service = EmailService.new
    @event = Event.find(params[:event_id]) if params[:event_id]
    
    if params[:template_id]
      @template = EmailTemplate.find(params[:template_id])
      @email_service.subject = @template.subject
      @email_service.body = @template.body
    end
    
    if params[:guest_id]
      @guest = Guest.find(params[:guest_id])
      # This allows the 'To:' field to be pre-filled with the guest's email
      @email_service.recipients = @guest.email
    end
  end
RUBY
  
  content.gsub!(/def new.*?end/m, new_logic)
  File.write(path, content)
  puts "EmailServicesController: Personalization logic added for specific guests."
end
