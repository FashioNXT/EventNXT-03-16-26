class ApplicationController < ActionController::Base
  before_action :authenticate_user!

  private

  def authenticate_user!
    # Link the session to the Current.user global object
    if session[:user_id]
      Current.user = User.find_by(id: session[:user_id])
    end

    # If we aren't in the middle of a handshake and have no user, go to Hub
    unless Current.user || action_name == 'set_role'
      redirect_to "http://localhost:3001", allow_other_host: true unless controller_name == 'sessions'
    end
  end
end
