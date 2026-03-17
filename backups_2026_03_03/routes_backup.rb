Rails.application.routes.draw do
  root to: 'events#index'
  
  get '/set_role', to: 'events#set_role'
  
  use_doorkeeper
  devise_for :users, controllers: { omniauth_callbacks: 'users/omniauth_callbacks' }
  
  resources :events do
    member { get :download_guests }
    resources :seats
    resources :guests do
      collection { post :import_spreadsheet }
      member { get :send_email_invitation }
    end
    resources :referrals, only: [:new, :edit, :update]
  end

  resources :email_services do
    member { get :send_email }
  end

  get '/book_seats/:rsvp_link', to: 'guests#book_seats', as: 'book_seats'
  patch '/update_commited_seats/:rsvp_link', to: 'guests#update_commited_seats', as: 'update_commited_seats'
  get '/new_referral/:random_code', to: 'referrals#new', as: 'new_referral'
end
