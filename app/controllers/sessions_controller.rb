class SessionsController < ApplicationController
  def set_role
    # Matching PlaNXT handshake logic
    if params[:email].present?
      user = User.find_or_create_by(email: params[:email])
      session[:user_id] = user.id
      session[:user_role] = params[:role]
      Current.user = user
      
      redirect_to root_path, notice: "Authenticated via Events360 as #{params[:role]}"
    else
      redirect_to login_path, alert: "Authentication failed: No email provided."
    end
  end

  def destroy
    reset_session
    # Redirect back to the Hub
    redirect_to "http://localhost:3001", allow_other_host: true
  end
end
