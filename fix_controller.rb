path = 'app/controllers/events_controller.rb'
content = File.read(path)
# Replace current_user with a check for our defined @current_user
content.gsub!('current_user', '@current_user')
File.write(path, content)
