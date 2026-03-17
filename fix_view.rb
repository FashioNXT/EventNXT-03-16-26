path = 'app/views/events/show.html.erb'
content = File.read(path)
# We replace the broken link with a direct database lookup for the seat ID
content.gsub!("link_to 'Edit', edit_event_seat_path(@event, seat)", 
              "link_to 'Edit', edit_event_seat_path(@event, @event.seats.find_by(category: seat[:category], section: seat[:section]) || seat)")
File.write(path, content)
