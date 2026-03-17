path = 'app/views/events/show.html.erb'
html = File.read(path)
# Redirect the button to the index page of email_services
html.gsub!(/href="[^"]*"\s*>\s*Email Template/, 'href="<%= email_services_path %>">Email Template')
File.write(path, html)
