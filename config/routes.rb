Rails.application.routes.draw do
  get "home", to: "pages#home"

  resources :restaurants, only: [:new, :create, :show, :edit, :update] do
    resources :visits, only: [:create]
  end

  resources :visits, only: [:index, :destroy]

  get "rankings", to: "rankings#index"

  get "sign_up", to: "sessions#new"
  post "sign_up", to: "sessions#create"

  get "login", to: "sessions#login"
  post "login", to: "sessions#authenticate"

  get "auth/google_oauth2/callback", to: "sessions#google"
  get "auth/failure", to: "sessions#google_failure"

  post "logout", to: "sessions#destroy"
  delete "logout", to: "sessions#destroy"

  get "my_visits", to: "visits#index"

  root "pages#home"
end
