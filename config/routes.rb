require 'sidekiq/web'

Rails.application.routes.draw do
  # Mount Sidekiq web interface at /sidekiq
  mount Sidekiq::Web => '/sidekiq'
  # Password Reset Routes
  resources :password_resets, only: [:new, :create] do
    collection do
      get :verify_code
      post :verify
      get :reset_form
      patch :reset_password
    end
  end
  namespace :admin do
    resources :reports, only: [:index, :show] do
      member do
        patch :resolve
        patch :dismiss
      end
    end
  end
  get 'search', to: 'search#index', as: :search
  get "users/check_username"
  get "users/check_email"
  post "users/validate_login"
  devise_for :users, controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations'
  }
  
  resources :users, only: [:show, :edit, :update, :destroy], path: 'u'
  
  resources :ponds do
    collection do
      get :check_name
    end
    member do
      post :join
      delete :leave
    end
    
    resources :members, controller: 'pond_members', only: [:index] do
      member do
        patch :promote
        patch :demote
      end
    end
    
    resources :reports, controller: 'pond_reports', only: [:index, :show] do
      member do
        patch :resolve
        patch :dismiss
      end
    end
  end
  
  resources :ripples do
    member do
      post :vote
      post :report
    end
    resources :comments, only: [:create]
  end
  
  resources :comments, only: [:edit, :update, :destroy] do
    member do
      post :vote
      post :report
    end
  end
  
  resources :reports, only: [:create]
  
  resources :notifications, only: [:index] do
    member do
      patch :mark_as_read
    end
    collection do
      patch :mark_all_as_read
    end
  end
  
  get "home/index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"
end
