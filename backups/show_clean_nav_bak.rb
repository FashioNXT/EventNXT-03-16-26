<style>
  .highlight-heading {
    background-color: #333; /* or any other dark grey color you prefer */
    color: #fff; /* text color for better visibility */
  }
</style>

<div class="container">
<div style="background: #e9ecef; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
  <h5 style="margin:0;"><strong>EVENT TICKETS WEBSITE:</strong> 
  <a href="<%= @event.ticket_url %>" target="_blank" style="color: #007bff; text-decoration: underline;"><%= @event.ticket_url.presence || "Link Not Provided" %></a></h5>
</div>  <div class="row">
    <div class="col-md-6">
      <!-- Event Details -->
      <h2 style="margin-left:20%;margin-bottom:20px;margin-top:40px; font-size: 56px; color: #333; text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.2);">Event Details</h2>
      <h3 style="margin-left:20%;margin-bottom:20px;margin-top:40px; font-size: 36px; color: #333; text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.2);"><%= @event.title %></h3>
      <p style="margin-left:20%;margin-bottom:20px;margin-top:10px; font-size: 16px; color: #333; text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.2);"><strong>Date:</strong> <%= @event.datetime %></p>
      <p style="margin-left:20%;margin-bottom:20px;margin-top:10px; font-size: 16px; color: #333; text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.2);"><strong>Address:</strong> <%= @event.address %></p>
      <div>
        <%= link_to "Edit", edit_event_path(@event), class: "btn btn-primary", style: "width: 200px;margin-left:20%;margin-bottom:20px;margin-top:10px;" %>
        <%= button_to "Delete", @event, method: :delete, class: "btn btn-danger", style: "width: 200px;margin-left:20%;margin-bottom:20px;margin-top:10px;" %>
      </div>
    </div>

    <!-- Image Section -->
    <div class="col-md-6">
      <% if @event.event_avatar.file.present? %>
        <img class="d-block mx-lg-auto img-fluid w-100 rounded shadow" src='<%= @event.event_avatar.url %>'
             alt='Event image' width="400" height="400" loading="lazy">
      <% end %>
    </div>
  </div>
</div>
<!--===================-->
<!--to display nested children-->
<h2 style="margin-left:20%;margin-bottom:20px;margin-top:40px; font-size: 56px; color: #333; text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.2);">Manage Seating Levels</h2>
<div class="container">
<div style="background: #e9ecef; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
  <h5 style="margin:0;"><strong>EVENT TICKETS WEBSITE:</strong> 
  <a href="<%= @event.ticket_url %>" target="_blank" style="color: #007bff; text-decoration: underline;"><%= @event.ticket_url.presence || "Link Not Provided" %></a></h5>
</div>  <table class="table table-striped table-hover">
    <thead>
      <tr class="highlight-heading">
        <th>Category</th>
        <th>Section</th>
        <th>Total Count</th>
        <th>Edit Seat</th>
      </tr>
    </thead>
    <tbody>
      <% @seats.each do |seat| %>
        <tr>
          <td><%= seat[:category] %></td>
          <td><%= seat[:section] %></td>
          <td><%= seat[:total_count] %></td>
          <td><%= link_to 'Edit', edit_event_seat_path(@event, @event.seats.find_by(category: seat[:category], section: seat[:section]) || seat), style: 'display: inline-block; padding: 10px 20px; background-color: #4caf50; color: #fff; text-decoration: none; border: none; border-radius: 5px; cursor: pointer;', class: 'button' %></td>
        </tr>
      <% end %>
    </tbody>
  </table>
</div>
<%= link_to 'Add New Seat', new_event_seat_path(@event), style: 'display: inline-block; padding: 10px 20px; background-color: #4caf50; color: #fff; text-decoration: none; border: none; border-radius: 5px; cursor: pointer;margin-left:25%;margin-bottom:30px', class: 'button' %>


<h2 style="margin-left:20%;margin-bottom:20px;margin-top:40px; font-size: 56px; color: #333; text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.2);">Seating Summary</h2>
<!--to add link for the nested children-->
<div class="container">
<div style="background: #e9ecef; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
  <h5 style="margin:0;"><strong>EVENT TICKETS WEBSITE:</strong> 
  <a href="<%= @event.ticket_url %>" target="_blank" style="color: #007bff; text-decoration: underline;"><%= @event.ticket_url.presence || "Link Not Provided" %></a></h5>
</div>  <table class="table table-striped table-hover">
    <thead>
      <tr class="highlight-heading">
        <th>Category</th>
        <th>Section</th>
        <th>Number of Guests</th>
        <th>Total Seats</th>
        <th>Allocated Seats</th>
        <th>Committed Seats</th>
        <th>Booked Seats</th>
        <th>Remaining Seats</th>
      </tr>
    </thead>
    <tbody>
      <% @seating_summary.each do |category| %>
        <tr>
          <td><%= category[:category] %></td>
          <td><%= category[:section] %></td>
          <td><%= category[:guests_count] %></td>
          <td><%= category[:total_seats] %></td>
          <td><%= category[:allocated_seats] %></td>
          <td><%= category[:commited_seats]%></td>
          <td><%= category[:tickets_sold] %></td>
          <td><%= category[:remaining_seats]%></td> 
        </tr>
      <% end %>
    </tbody>
  </table>
</div>


<style>
  .heading-container {
    position: relative;
    display: inline-block;
  }

  .heading-tooltip {
    visibility: hidden;
    width: 80%;
    background-color: #555;
    color: #fff;
    text-align: center;
    border-radius: 6px;
    padding: 10px;
    position: absolute;
    z-index: 1;
    bottom: 125%;
    left: 50%;
    transform: translateX(-50%);
    opacity: 0;
    transition: opacity 0.3s;
  }

  .heading-container:hover .heading-tooltip {
    visibility: visible;
    opacity: 1;
  }
</style>



<div class="heading-container">
<div class="mb-3"> 
<div class="mb-3"> 
  <%= link_to "Send Referral Email", new_email_service_path(event_id: @event.id), class: "btn btn-primary shadow-sm" %> 
</div></div><h2 style="margin-left:20%; margin-bottom:20px; margin-top:40px; font-size: 56px; color: #333; text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.2); white-space: nowrap; text-overflow: ellipsis; max-width: 100%;">Manage Invited Guests</h2>
<div class="email-actions-top" style="margin: 15px 0; padding: 15px; background: #e9ecef; border-radius: 8px; border: 1px solid #ced4da;">
  <h4 style="margin-top:0;">Email Template</h4>
  <div class="dropdown d-inline">
  <button class="btn btn-primary dropdown-toggle" type="button" id="dropdownMenuButton" data-toggle="dropdown" aria-haspopup="true" aria-expanded="false">
    EMAIL TEMPLATE
  </button>
  <div class="dropdown-menu" aria-labelledby="dropdownMenuButton">
    <a class="dropdown-item" href="<%= email_templates_path %>">1: RSVP Invitation (Student Original)</a>
    <a class="dropdown-item" href="<%= email_templates_path %>">2: Referral Invitation (Student Original)</a>
    <a class="dropdown-item" href="<%= email_templates_path %>">3: Invitation Email</a>
    <a class="dropdown-item" href="<%= email_templates_path %>">4: Information Email</a>
    <a class="dropdown-item" href="<%= email_templates_path %>">5: RSVP Expiration Email</a>
    <a class="dropdown-item" href="<%= email_templates_path %>">6: Referral Rewards</a>
  </div></div>
  <button class="btn btn-info" style="background-color: #17a2b8; color: white; padding: 8px 16px; border-radius: 4px; border: none; cursor: pointer; margin-left: 10px;">Select All Guests</button>
</div><div class="heading-tooltip">
<strong>NOTIFICATION(!): If you choose to upload a certain .xlsx file or a certain .csv file to enter the guest data, please note that some columns have to emerge with non-empty data such as Section.</strong>
</div>
</div>
<!--to add link for the nested children-->
<div class="container">
<div style="background: #e9ecef; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
  <h5 style="margin:0;"><strong>EVENT TICKETS WEBSITE:</strong> 
  <a href="<%= @event.ticket_url %>" target="_blank" style="color: #007bff; text-decoration: underline;"><%= @event.ticket_url.presence || "Link Not Provided" %></a></h5>
</div>  <table class="table table-striped table-hover">
    <thead>
      <tr class="highlight-heading">
        <th>First name</th>
        <th>Last name</th>
        <th>Email Template</th>
        <th>Affiliation</th>
        <th>Category</th>
        <th>Section</th>
        <th>Allocated seat</th>
        <th>Committed seats</th>
        <th>Status</th>
        <th>Edit guest</th>
        <th>Destroy guest</th><th>ACTION</th>
      </tr>
    </thead>
    <tbody>
      <% @guests.each do |guest| %>
        <tr>
          <td><%= guest[:first_name] %></td>
          <td><%= guest[:last_name] %></td>
          <td><%= guest[:email] %></td>
          <td><%= guest[:affiliation] %></td>
          <td><%= guest[:category] %></td>
          <td><%= guest[:section] %></td>
          <td><%= guest[:alloted_seats] %></td>
          <td><%= guest[:commited_seats] %></td>
          <td><%= guest[:status] %></td>
          <td><%= link_to 'Edit', edit_event_guest_path(@event, guest), style: 'display: inline-block; padding: 10px 20px; background-color: #4caf50; color: #fff; text-decoration: none; border: none; border-radius: 5px; cursor: pointer', class: 'button' %></td>
          <td><div class="dropdown">
  <button class="btn btn-sm btn-primary dropdown-toggle" type="button" data-toggle="dropdown" aria-haspopup="true" aria-expanded="false">
    ACTION
  </button>
  <div class="dropdown-menu">
    <a class="dropdown-item" href="#">RSVP Invitation</a>
    <a class="dropdown-item" href="#">Referral Invitation</a>
    <a class="dropdown-item" href="#">Invitation Email</a>
    <a class="dropdown-item" href="#">Information Email</a>
    <a class="dropdown-item" href="#">RSVP Expiration Email</a>
    <a class="dropdown-item" href="#">Referral Rewards</a>
  </div>
</div></td>
        </tr>
      <% end %>
    </tbody>
  </table>
</div>
<div style="margin-left: 0%;">
<div style="margin-left: 25%; margin-bottom: 30px;">
  
  <div id="link-add-new-guest">
     <%= link_to 'Add Guest', new_event_guest_path(@event) %>
  </div>

  <div id="link-import-guests">
    <%= form_with(url: import_spreadsheet_event_guests_path(@event), multipart: true) do |form|%>
      <div class="form-field">
        <%= form.label "Choose Spreadsheet File" %>
        <%= form.file_field :file, id: "guest-list-attach" %>
        <%= form.hidden_field :event_id, value:@event.id %>
      </div>

      <div class="form-action">
        <%= form.submit "Upload Guests"%>
      </div>
    <% end %>
  </div>

  <div style="margin-left: 25%; margin-bottom: 10px;">
  <%= link_to 'Download Guest List', download_guests_event_path(@event, format: :csv), 
      class: 'download-btn' %>
  </div>
</div>
  
  
<!-- Ticket Sales -->
<div>
  <%= render partial: "ticket_sales/index", locals: { 
    event: @event, 
    external_events: @external_events, 
    ticket_sales: @ticket_sales
  } %>
</div>

 

<!--to be added-->

<div class="heading-container">
<h2 style="margin-left:20%; margin-bottom:20px; margin-top:40px; font-size: 56px; color: #333; text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.2); white-space: nowrap; text-overflow: ellipsis; max-width: 100%;">Manage Referrals</h2>
<div class="heading-tooltip">
<strong>NOTIFICATION (!): If you change the box office data by uploading a new .xlsx file, please make sure that all rows from the previous .xlsx files are kept and retain in this current newly updated .xlsx file. Otherwise 
you will find tickets information in the referral table below from the previous .xlsx files but not from the current updated .xlsx file. Also when you change the box office data by uploading a new .xlsx file, you need to do 
  recalculation of the rewards to make sure the reward calculation is correct for each referral row in the following table. </strong>
</div>
</div>
<div class="container">
<div style="background: #e9ecef; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
  <h5 style="margin:0;"><strong>EVENT TICKETS WEBSITE:</strong> 
  <a href="<%= @event.ticket_url %>" target="_blank" style="color: #007bff; text-decoration: underline;"><%= @event.ticket_url.presence || "Link Not Provided" %></a></h5>
</div>  <table class="table table-striped table-hover">
    <thead>
      <tr class="highlight-heading">
        <th>Email Template</th>
        <th>Name</th>
        <th>Referred</th>
        <th>Status</th>
        <th>Tickets</th>
        <th>Amount</th>
        <th>Input Reward</th>
        <th>Rewards</th>
        <th>Calculation</th>
      </tr>
      <% @referral_data.each do |referraldatum| %>
       <tr>
        <td><%= referraldatum.email %></td>
        <td><%= referraldatum.name %></td>
        <td><%= referraldatum.referred %></td>
        <td><%= referraldatum.status %></td>
        <td><%= referraldatum.tickets %></td>
        <td><%= referraldatum.amount %></td>
        <td><%= referraldatum.reward_input %></td>
        <td><%= referraldatum.reward_value %></td>
        <td><%= link_to 'Calculate', edit_event_referral_path(@event, referraldatum) %></td>
       </tr>
      <% end %>
    </thead>
    <tbody>
    </tbody>
  </table>
</div><script>
  function selectAllGuests() {
    document.querySelectorAll('.guest-checkbox').forEach(cb => cb.checked = true);
  }
</script>
