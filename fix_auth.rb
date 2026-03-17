['app/controllers/seats_controller.rb', 'app/controllers/guests_controller.rb'].each do |path|
  next unless File.exist?(path)
  content = File.read(path)
  content.gsub!('current_user', '@current_user')
  File.write(path, content)
  puts "Fixed Auth in #{path}"
end
