Rails.application.routes.draw do
  devise_for :users
  resources :email_templates 
  resources :events do
    resources :seats 
    resources :guests do
      collection { post :import }
    end
    member do
      post :send_embedded_email
      post :import_box_office
    end
  end
  root "events#index"
end
