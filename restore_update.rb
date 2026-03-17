path = 'app/controllers/guests_controller.rb'
content = File.read(path)

update_method = <<-RUBY
  def update
    @guest = @event.guests.find(params[:id])
    if @guest.update!(guest_params)
      flash[:notice] = "Guest updated successfully."
      redirect_to event_path(@event)
    else
      render :edit, status: :unprocessable_entity
    end
  end
RUBY

# Insert the update method before the 'private' keyword
if !content.include?('def update')
  content.sub!(/private/, update_method + "\n  private")
  File.write(path, content)
  puts "GuestsController: 'def update' action successfully injected."
else
  puts "GuestsController: Update action already exists. Overwriting to ensure accuracy..."
  # Replace existing broken update with our clean one
  content.gsub!(/def update.*?end/m, update_method)
  File.write(path, content)
end
