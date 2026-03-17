path = 'app/views/events/show.html.erb'
content = File.read(path)

# Only run if we find the select tag and the button is missing
if content.include?('<select') && !content.include?('type="submit"')
  
  # Inject the button after the select tag
  content.gsub!('</select>', '</select><button type="submit" class="btn btn-primary btn-sm" style="margin-left:5px;">Go</button>')
  
  # Wrap the cell in the functional form for the handshake
  content.gsub!(/<td>\s*<select/, '<td><form action="/email_services/new" method="get" data-turbo="false" style="display:flex;"><input type="hidden" name="event_id" value="<%= @event.id %>"><input type="hidden" name="guest_id" value="<%= guest.id %>"><select')
  
  # Close the form tag properly
  content.gsub!(/Go<\/button>\s*<\/td>/, 'Go</button></form></td>')
  
  File.write(path, content)
  puts "Handshake and Go button fixed successfully."
else
  puts "Check skipped: Button already exists or Select tag missing."
end
