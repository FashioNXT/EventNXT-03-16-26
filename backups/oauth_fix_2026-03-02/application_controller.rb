class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  
  # This ensures the 'Loose Wrapper' only allows users coming from the Portal
  def authenticate_user!
    if session[:user_id].nil? && !auth_path?
      redirect_to "http://localhost:3001"
    end
  end

  private

  def auth_path?
    request.path.start_with?('/users/auth') || request.path.start_with?('/set_role')
  end
end
