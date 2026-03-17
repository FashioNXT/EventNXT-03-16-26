path = 'app/controllers/guests_controller.rb'
content = File.read(path)
# Ensure ALL instances of current_user in the file become @current_user
content.gsub!('current_user', '@current_user')
File.write(path, content)
