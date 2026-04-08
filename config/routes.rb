Rails.application.routes.draw do
  # Home
  root "home#show"

  # Authentication
  resource :session, only: %i[new create destroy] do
    post :identify, on: :collection
  end
  resources :magic_links, only: %i[create show]
  resource :registration, only: %i[new create]
  resources :passwords, param: :token

  # Phone verification
  resources :phone_verifications, only: %i[new create] do
    member do
      get :verify
      patch :confirm
    end
  end

  # OAuth
  get "/auth/:provider/callback", to: "oauth_callbacks#create"
  get "/auth/failure", to: "oauth_callbacks#failure"

  # Static pages
  get "/privacy", to: "pages#privacy", as: :privacy
  get "/terms", to: "pages#terms", as: :terms
  get "/hell-yes-scale", to: "hell_yes_scale#show", as: :hell_yes_scale

  # Profiles
  get "/who-is/:handle", to: "profiles#show", as: :whois
  get "/how-is/:handle", to: "profiles#show", as: :howis
  get "/whois/:handle", to: redirect("/who-is/%{handle}")
  get "/howis/:handle", to: redirect("/how-is/%{handle}")
  get "/profile/edit", to: "profiles#edit", as: :edit_profile
  patch "/profile", to: "profiles#update", as: :profile
  resources :life_updates, only: %i[new create edit update]

  # Modules
  resources :modules, only: %i[index create] do
    collection do
      delete :leave, action: :destroy
    end
  end

  # Notifications (shared across modules)
  resources :notifications, only: %i[index update] do
    collection do
      patch :mark_all_read
    end
  end

  # Settings
  resource :settings, only: %i[show update]

  # Google Calendar OAuth (per-user, separate from sign-in OAuth)
  resource :google_calendar_connection, only: %i[create destroy] do
    get :callback, on: :collection
  end

  # ── Promise Tracker ──────────────────────────────────────────────
  get "/promises", to: "promise_dashboard#show", as: :promises_root

  resources :promises, only: %i[index show new create] do
    member do
      patch :accept
      patch :decline
      patch :fulfill
      patch :report
      patch :confirm
      get :renegotiate
      patch :propose_renegotiation
      patch :confirm_renegotiation
      patch :withdraw_renegotiation
      get :cancel
      patch :propose_cancellation
      patch :confirm_cancellation
      patch :reject_cancellation
      patch :revoke_satisfaction
    end
  end

  resources :customer_relationships, only: %i[index new create update destroy]
  resources :invitations, only: %i[new create]
  resources :challenges, only: %i[index] do
    post :enroll, on: :member
  end

  resource :onboarding, only: :show, controller: "onboarding" do
    post :save_estimate, on: :member
    post :begin_tutorial, on: :member
    post :simulate_lapse, on: :member
    patch :complete, on: :member
    delete :delete_tutorial_promises, on: :member
    post :restart, on: :member
    post :exit_tutorial, on: :member
  end

  namespace :training do
    resources :lessons, only: %i[index show]
  end

  # ── Connection Games ──────────────────────────────────────────────
  get "/t-group", to: "t_group#show", as: :t_group
  post "/t-group/rsvp", to: "t_group#rsvp", as: :t_group_rsvp
  get "/cgames", to: "connection_games#show", as: :connection_games
  get "/cgames/welcome", to: redirect("/cgames")
  get "/cgames/dashboard", to: "cg_dashboard#show", as: :cg_dashboard
  patch "/cgames/dashboard", to: "cg_dashboard#update"
  delete "/cgames/dashboard", to: "cg_dashboard#destroy"
  resources :reflections, only: %i[new create]
  resources :comments, only: %i[create]
  get "/cgames/coaching", to: "cg_coaching#show", as: :cg_coaching
  resources :events do
    resources :event_sessions, only: %i[new create edit update]
  end

  # ── Friends on Call ────────────────────────────────────────────────
  get "/friends", to: "friends_dashboard#show", as: :friends_root
  resources :friendships, only: %i[create destroy]

  # ── CoBALT ───────────────────────────────────────────────────────
  get "/cobalt/initiation", to: "cobalt#initiation", as: :cobalt_initiation

  # ── Education ────────────────────────────────────────────────────
  get "/education", to: "education#show", as: :education_root
  get "/education/philosophy", to: "education#philosophy"
  get "/education/vision", to: "education#vision"
  get "/education/inspirations", to: "education#inspirations"
  get "/education/poetry", to: "education#poetry"
  get "/education/meet", to: "education#meet"
  get "/education/resources", to: "education#resources"
  get "/education/videos", to: "education#videos"

  # ── Authentic Poetry ──────────────────────────────────────────────
  resources :poems, path: "poetry", only: %i[index show]

  # ── Videos (shared) ─────────────────────────────────────────────
  get "/my/videos", to: "videos#mine", as: :my_videos
  resources :videos, only: %i[index show new create edit update]

  # ── Action Game ───────────────────────────────────────────────────
  get "/actions", to: "action_dashboard#show", as: :actions_root
  get "/actions/history", to: "aktions#index", as: :actions_history
  resource :action_game_profile, only: %i[update], path: "actions/settings"
  resources :action_teams, path: "actions/teams", except: %i[show] do
    member do
      post :retag
    end
  end
  resources :aktions, path: "actions", only: %i[show create update] do
    member do
      patch :stop
    end
  end
  resources :action_imports, only: %i[new create], path: "actions/import" do
    collection do
      post :preview
    end
  end
  resources :action_exports, only: %i[new create], path: "actions/export" do
    collection do
      post :preview
    end
  end

  # ── Missing Manual ─────────────────────────────────────────────────
  get   "/manual",                     to: "manual#index",          as: :manual_root
  get   "/manual/answer",              to: "manual#answer",         as: :manual_answer
  get   "/manual/answer/:question_id", to: "manual#answer",         as: :manual_answer_question
  post  "/manual/answer",              to: "manual#save_answer",    as: :manual_save_answer
  get   "/manual/questions",           to: "manual#questions",      as: :manual_questions
  patch "/manual/profile",             to: "manual#update_profile", as: :manual_profile
  get   "/manual/from/:handle",        to: "manual#from",           as: :manual_from
  resources :missing_manual_shares, only: %i[new create destroy], path: "manual/shares"
  resources :missing_manual_questions, only: %i[new create], path: "manual/custom-questions"

  # ── Welcome What Is ────────────────────────────────────────────────
  get "/welcome", to: "welcome_dashboard#show", as: :welcome_root
  post "/welcome/test_check_in/:user_id", to: "welcome_dashboard#test_check_in", as: :welcome_test_check_in
  resource :welcome_profile, only: %i[edit update], path: "welcome/profile"
  resources :welcome_strategies, only: %i[create destroy], path: "welcome/strategies"
  get "/welcome/below-the-line", to: "welcome_below_the_line#show", as: :welcome_below_the_line
  resources :welcome_resources, only: %i[create update destroy], path: "welcome/resources"
  resources :welcome_partnerships, only: %i[new create], path: "welcome/partner" do
    member do
      patch :accept
      patch :end_partnership
    end
  end
  resources :welcome_teams, only: %i[new create], path: "welcome/teams" do
    member do
      patch :accept
      patch :decline
      patch :leave
    end
  end
  get "/welcome/check_in/:token", to: "welcome_check_ins#show", as: :welcome_check_in
  patch "/welcome/check_in/:token", to: "welcome_check_ins#update"

  # ── Admin ────────────────────────────────────────────────────────
  namespace :admin do
    get "/", to: "dashboard#show", as: :root
    resources :users, only: %i[index show update destroy] do
      member do
        post :impersonate
        patch :ban
        patch :unban
      end
    end
    post :stop_impersonating, to: "users#stop_impersonating"
    resources :promises, only: %i[index show edit update destroy]
    resources :modules, only: %i[index] do
      patch :update_setting, on: :member
    end
    resources :module_registrations, only: %i[index update]
    resources :aktions, only: %i[index show]
    resources :videos, only: %i[index show edit update destroy]
    resources :participants
    resources :missing_manual_questions, only: %i[index update]
  end

  # Webhooks
  post "/webhooks/zoom", to: "zoom_webhooks#create"

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Solid Queue dashboard — admin only (auth handled in initializer)
  mount MissionControl::Jobs::Engine, at: "/jobs"
end
