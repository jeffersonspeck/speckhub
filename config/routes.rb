Rails.application.routes.draw do
  patch "locale/:locale", to: "locales#update", as: :locale,
        constraints: { locale: /pt-BR|en/ }
  resources :links do
    member do
      get :qrcode
    end
  end
  get "/qrcode/:token", to: "links#redirect", as: :redirect_link
  devise_for :users, controllers: { sessions: "users/sessions", registrations: "users/registrations", confirmations: "users/confirmations" }
  devise_scope :user do
    authenticated :user do
      root to: "home#index", as: :authenticated_root
    end

    unauthenticated do
      if Rails.env.production?
        constraints(lambda { |req| req.subdomain.gsub(/^www\./, "") == "hub" }) do
          root to: "static_pages#home", as: :hub_root
        end

        constraints(lambda { |req| req.subdomain.blank? || req.subdomain == "www" }) do
          root to: "static_pages#speck", as: :default_root
        end
      else
        root to: "static_pages#home", as: :unauthenticated_root
      end
    end

    get "/users/sign_out" => "users/sessions#destroy"
  end

  resources :users, only: %i[index edit show update]
  resources :users, only: :destroy do
    put :lock_unlock, on: :member
    patch :toggle_active, on: :member
  end

  resources :platform_rules, only: %i[index edit update] do
    patch :toggle, on: :member
  end

  resources :curriculum_item_types, except: :show do
    patch :toggle, on: :member
    patch :move_up, on: :member
    patch :move_down, on: :member
  end
  resources :research_project_types, except: :show do
    patch :toggle, on: :member
    patch :move_up, on: :member
    patch :move_down, on: :member
  end
  resources :contributor_roles, except: :show do
    patch :toggle, on: :member
    patch :move_up, on: :member
    patch :move_down, on: :member
    post :quick_create, on: :collection
  end
  resources :profile_link_types, except: :show do
    patch :toggle, on: :member
    patch :move_up, on: :member
    patch :move_down, on: :member
  end
  resource :profile_seo_setting, only: %i[edit update]
  resources :supporters, except: :show do
    patch :toggle, on: :member
    patch :move_up, on: :member
    patch :move_down, on: :member
  end
  resource :about_content, only: %i[edit update]
  resources :help_contents, except: :show
  resources :notifications, only: :show do
    patch :mark_all_as_read, on: :collection
  end
  resources :messages, only: %i[index create]
  get "help/:key", to: "help_contents#widget", as: :help_widget, constraints: { key: /[a-z0-9_]+/ }

  get "hub", to: "static_pages#home", as: :hub_home
  get "speck", to: "static_pages#speck", as: :speck_home
  get "about", to: "static_pages#about", as: :speck_about
  get "sobre-nos", to: "static_pages#about_us", as: :about_us
  get "download", to: "static_pages#download", as: :speck_download
  get "painel" => "home#index", as: :painel
  resource :journey, only: :show
  resources :research_portfolios do
    resource :contributor_alert, controller: "research_contributor_alerts", only: :create
    member do
      patch :attach_research
      delete "research/:research_project_id", action: :detach_research, as: :detach_research
    end
  end
  resource :journey_profile, only: %i[edit update]
  resources :journey_categories, only: %i[index create edit update destroy] do
    patch :move_up, on: :member
    patch :move_down, on: :member
  end
  resources :editor_images, only: :create
  resources :research_projects do
    match :import, on: :collection, via: %i[get post]
    resource :contributor_alert, controller: "research_contributor_alerts", only: :create
    member do
      patch :notification_preference
      patch :move_up
      patch :move_down
    end
    resources :updates, controller: "research_project_updates", only: %i[create update destroy] do
      member { patch :toggle_status; patch :move_up; patch :move_down }
      resources :comments, controller: "research_project_update_comments", only: %i[create update destroy] do
        member { patch :toggle_status }
      end
    end
    resources :images, controller: "research_project_images", only: %i[index create]
    resources :radar_links, controller: "research_project_radar_links", only: %i[create destroy]
    resources :delphi_studies, only: %i[new create show edit update destroy] do
      member { patch :complete; patch :toggle_public_results; get :report_pdf }
      resources :delphi_participants, only: %i[create show update destroy] do
        member { post :resend_invite }
      end
      resources :delphi_participant_groups, only: %i[create update destroy]
      resources :delphi_rounds, only: %i[create show update] do
        member { patch :open; patch :close; post :start_pretest; delete :reset_pretest; post :remind_pending }
        resources :delphi_statements, only: %i[create update destroy]
      end
    end
    resources :reading_circles, only: %i[new create show edit update destroy] do
      member { patch :close; patch :reopen; patch :toggle_open_link; get :report_pdf }
      resources :reading_circle_participants, only: %i[create destroy] do
        member { post :resend_invite }
      end
    end
  end
  resources :radar_items, path: "radar"
  resources :radar_imports, only: :create
  resource :radar_pin, only: %i[create destroy]
  resources :radar_subscriptions, only: %i[create destroy]
  resources :research_contributors, only: %i[destroy] do
    member do
      patch :accept
      patch :decline
    end
    collection { get :mine }
  end
  resources :delphi_studies, only: [] do
    collection { get :mine }
  end
  resources :reading_circles, only: [] do
    collection { get :mine }
  end
  resources :curriculum_items do
    post :create_from_participant, on: :collection, path: "from-participant/:participant_id"
    patch :update_visibility, on: :member, path: "visibility"
    patch :move_up, on: :member
    patch :move_down, on: :member
  end
  resources :lattes_imports, path: "importar-lattes", only: %i[index create show update destroy] do
    post :refresh, on: :member
  end
  get "autocomplete/:resource", to: "autocomplete#show", as: :autocomplete,
      constraints: { resource: /users|companies|journey_categories|research_portfolios|research_projects|certificate_templates|contributor_roles|radar_events/ }
  post "navigation_favorites/toggle", to: "navigation_favorites#toggle", as: :toggle_navigation_favorite
  resources :discussions do
    resources :discussion_comments, only: :create, path: "comments"
  end
  resources :discussion_comments, only: :destroy
  resources :content_reports, only: %i[index show new create update]
  resources :follows, only: %i[create destroy]
  get "timeline", to: "timeline#index", as: :timeline
  get "discover", to: "discover#index", as: :discover
  get "meu-perfil", to: "public_profiles#mine", as: :my_profile
  get "p/:slug/trabalhos/:research_project_id", to: "public_profiles#research", as: :public_profile_research
  get "p/:slug", to: "public_profiles#show", as: :public_profile
  get "instituicao/:slug", to: "public_company_profiles#show", as: :public_company_profile
  get "sitemap.xml", to: "seo#sitemap", defaults: { format: :xml }, as: :sitemap
  get "robots.txt", to: "seo#robots", defaults: { format: :text }, as: :robots
  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "event_details/:id", to: "events#event_details", as: :event_details
  get "events_public", to: "events#events_public", as: :events_public
  post "select_company", to: "home#select_company"
  post "certificates/validate", to: "certificates#lookup", as: :lookup_certificate
  get "my-certificates", to: "certificates#mine", as: :my_certificates
  get "certificates/validate/:token", to: "certificates#validate", as: :validate_certificate

  get "delphi/resultados/:token", to: "delphi_public_results#show", as: :delphi_public_results
  get "delphi/:token", to: "delphi_responses#show", as: :delphi_participant_portal
  patch "delphi/:token", to: "delphi_responses#update"
  patch "delphi/:token/accept", to: "delphi_responses#accept", as: :accept_delphi_participant_portal
  patch "delphi/:token/decline", to: "delphi_responses#decline", as: :decline_delphi_participant_portal

  get "roda-de-leitura/link/:token", to: "reading_circle_open_links#show", as: :reading_circle_open_link
  post "roda-de-leitura/link/:token", to: "reading_circle_open_links#create"
  get "roda-de-leitura/:token", to: "reading_circle_responses#show", as: :reading_circle_portal
  patch "roda-de-leitura/:token", to: "reading_circle_responses#update"

  get "termosdeuso", to: "static_pages#termosdeuso"
  get "politicadeprivacidade", to: "static_pages#politicadeprivacidade"

  resources :certificate_elements
  resources :event_participants, only: :index
  resources :certificates, only: %i[index show edit update destroy]
  resources :certificate_templates
  resources :companies do
    patch :toggle_active, on: :member
    post :quick_create, on: :collection
    member do
      get :new_membership
      post :request_membership
      patch :transfer_ownership
    end
    resources :links, only: :index
    resources :radar_items, path: "radar", controller: "company_radar_items"
    resources :events, except: :show do
      member do
        patch :toggle_publish
        patch :toggle_finish
      end
    end
  end
  resources :events, only: :show do
    resources :event_participants, only: %i[show new create edit update destroy] do
      get :generate_certificate, on: :member
      patch :toggle_approval, on: :member
      patch :upload_attachments, on: :member
      delete :remove_attachment, on: :member
    end
    resources :certificates, only: %i[show new create update]
    resources :subevents, only: :destroy
  end
  resources :company_users do
    collection do
      get :requests
      get :mine
    end
    member do
      patch :accept
      patch :decline
      patch :request_ownership
      patch :approve_ownership
      patch :reject_ownership
    end
  end
  resources :company_roles, except: :show do
    patch :toggle, on: :member
    patch :move_up, on: :member
    patch :move_down, on: :member
    resource :company_role_permissions, only: %i[edit update]
  end
  resources :company_relationships, only: %i[index new create destroy] do
    member do
      patch :accept
      patch :decline
    end
  end
end
