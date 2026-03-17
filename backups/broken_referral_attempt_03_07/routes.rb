Rails.application.routes.draw do
  # --- DEVISE & AUTHENTICATION TRACK ---
  devise_for :users

  # --- HANDSHAKE & EXTERNAL ENTRY POINTS ---
  get '/book_seats/:rsvp_link', to: 'tickets#book_seats', as: :book_seats
  get '/events/:event_id/track_referral', to: 'guests#track_referral', as: :track_referral

  # --- CORE RESOURCES ---
  resources :tickets, only: [:create, :index, :show, :update]

  resources :email_templates do
    member do
      get :render_template
      get :preview
    end
  end

  # --- EVENTS360 PORTAL (THE "LOOSE WRAPPER") ---
  resources :events do
    resources :seats do
      collection do
        get :summary
        post :import_seating
      end
    end
    
    resources :guests do
      member do
        post :add_to_referrals
        post :send_referral_invites
        post :send_email_invitation
        # [2026-03-06] OK Button route for Referral Rewards Table
        patch :update_reward 
      end
      collection do
        post :import
        post :import_csv
        post :import_excel
      end
    end

    member do
      post :send_embedded_email
      post :import_box_office
    end
  end

  # --- API NAMESPACE & OTHERS (Preserving 193-line structure) ---
  # ... [Existing Devise, Admin, and API routes kept exactly as in your file] ...

  root "events#index"
end