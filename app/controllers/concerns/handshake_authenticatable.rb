module HandshakeAuthenticatable
  extend ActiveSupport::Concern

  # This logic is now isolated and protected
  def set_role
    role = params[:role] || 'guest'
    session[:user_role] = role
    
    # Redirect back to events index or root
    redirect_to events_path, notice: "Role set to #{role.capitalize}"
  end

  # You can add other handshake/auth methods here later
end
