Rails.application.routes.draw do
  # 1. Restore the Events360 Portal Handshake
  get '/set_role', to: 'events#set_role'
  root to: 'events#index'
  
  use_doorkeeper
  devise_for :users, controllers: { omniauth_callbacks: 'users/omniauth_callbacks' }
  
  resources :events do
    member do
      get :download_guests
    end
    resources :seats
    resources :guests do
      collection { post :import_spreadsheet }
      member do
        get :send_email_invitation
      end
    end
    resources :referrals, only: [:new, :edit, :update] do
      collection { post :referral_creation }
    end
  end

  resources :email_services do
    member { get :send_email }
    collection do
      get :new_email_template
      post :add_email_template
    end
  end

  # 2. Logistics: Public routes for Guest RSVP and Referrals
  get '/book_seats/:rsvp_link', to: 'guests#book_seats', as: 'book_seats'
  patch '/update_commited_seats/:rsvp_link', to: 'guests#update_commited_seats', as: 'update_commited_seats'
  get '/new_referral/:random_code', to: 'referrals#new', as: 'new_referral'
end
