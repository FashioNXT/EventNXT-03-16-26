Rails.application.routes.draw do
  root to: 'events#index'
  
  # The Door: This is what the Portal card should hit
  get '/auth/portal', to: 'users/omniauth_callbacks#passthru', as: :portal_auth
  
  # The Landing: Where user chooses their role
  get '/set_role', to: 'events#set_role'
  
  use_doorkeeper
  devise_for :users, controllers: { omniauth_callbacks: 'users/omniauth_callbacks' }
  
  resources :events do
    member { get :download_guests }
    resources :guests do
      member { get :send_email_invitation }
    end
  end

  get '/book_seats/:rsvp_link', to: 'guests#book_seats', as: 'book_seats'
  patch '/update_commited_seats/:rsvp_link', to: 'guests#update_commited_seats', as: 'update_commited_seats'
end
