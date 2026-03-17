path = 'app/views/events/show.html.erb'
content = File.read(path)

# Look for the dropdown list you just showed me
if content.include?('<select')
  # 1. Ensure the 'Go' button is added after the closing select tag
  unless content.include?('type="submit"')
    content.gsub!('</select>', '</select><button type="submit" class="btn btn-primary btn-sm" style="margin-left:5px;">Go</button>')
  end
  
  # 2. Wrap the dropdown and button in a functional form
  unless content.include?('action="/email_services/new"')
     # This regex looks for the table cell opening and the select tag to wrap them
     content.gsub!(/<td>\s*<select/, '<td><form action="/email_services/new" method="get" data-turbo="false" style="display:flex;"><input type="hidden" name="event_id" value="<%= @event.id %>"><input type="hidden" name="guest_id" value="<%= guest.id %>"><select')
     # This closes the form tag at the end of the cell
     content.gsub!(/Go<\/button>\s*<\/td>/, 'Go</button></form></td>')
  end
  
  File.write(path, content)
  puts "SUCCESS: Handshake and Go button injected."
else
  puts "Select tag not found in the view."
end
