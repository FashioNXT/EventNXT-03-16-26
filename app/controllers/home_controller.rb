class HomeController < ApplicationController
  # We skip this here so the landing page always loads even if not logged in
  skip_before_action :require_user_logged_in!, raise: false

  def index
    @events = Event.all
    # Debugging: this will print the number of events to your terminal logs
    Rails.logger.info "Found #{@events.count} events for the home page."
  end
end
