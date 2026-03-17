Rails.application.routes.draw do
  get '/set_role', to: 'events#set_role'
  root to: 'events#index'
  use_doorkeeper
  devise_for :users, controllers: { omniauth_callbacks: 'users/omniauth_callbacks' }
  
  resources :events do
    member do
      get :download_guests
    end
    resources :seats
    resources :referrals, only: [:new, :edit, :update] do
      collection do
        post :referral_creation
      end
    end
    resources :guests do
      member do
        get :send_email_invitation
      end
      collection { post :import_spreadsheet }
    end
  end

  resources :email_services do
    member { get :send_email }
    collection do
      get :new_email_template
      get :edit_email_template
      post :add_email_template
    end
  end

  get '/book_seats/:rsvp_link', to: 'guests#book_seats', as: 'book_seats'
  patch '/update_commited_seats/:rsvp_link', to: 'guests#update_commited_seats', as: 'update_commited_seats'
  get '/users/auth/failure', to: 'users/omniauth_callbacks#failure'
end
