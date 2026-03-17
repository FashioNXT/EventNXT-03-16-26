path = 'app/controllers/guests_controller.rb'
content = File.read(path)

# Define the params method based on your actual Guest Columns
params_method = <<-RUBY

  def guest_params
    params.require(:guest).permit(
      :first_name, :last_name, :email, :affiliation, 
      :category, :section, :alloted_seats, :commited_seats, 
      :guest_commited, :status
    )
  end
RUBY

# Insert it before the final 'end' of the class
if !content.include?('def guest_params')
  content.sub!(/^end\s*$/, params_method + "\nend")
  File.write(path, content)
  puts "GuestsController: guest_params whitelist restored."
else
  puts "GuestsController: guest_params already exists, skipping injection."
end
