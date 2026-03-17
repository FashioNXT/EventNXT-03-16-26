path = 'app/controllers/guests_controller.rb'
if File.exist?(path)
  content = File.read(path)
# Insert the skip_before_action if it's not already there
  unless content.include?('skip_before_action :authenticate_user!')
    content.sub!(/class GuestsController < ApplicationController/, 
                 "class GuestsController < ApplicationController\n  skip_before_action :authenticate_user!, raise: false")
  end
  
  # Ensure the update action uses @current_user logic
  content.gsub!('current_user', '@current_user')
  
  File.write(path, content)
  puts "GuestsController: Authentication unlocked for Portal handshake."
end
