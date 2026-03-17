path = 'app/controllers/email_services_controller.rb'
if File.exist?(path)
  content = File.read(path)
  # Ensure the 'new' action looks up the template and event
  new_logic = <<-RUBY
  def new
    @email_service = EmailService.new
    if params[:template_id]
      @template = EmailTemplate.find(params[:template_id])
      @email_service.subject = @template.subject
      @email_service.body = @template.body
    end
    @event = Event.find(params[:event_id]) if params[:event_id]
  end
RUBY
  content.gsub!(/def new.*?end/m, new_logic)
  content.gsub!('current_user', '@current_user')
  File.write(path, content)
  puts "EmailServicesController updated to handle templates."
end
