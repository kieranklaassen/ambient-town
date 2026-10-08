Rails.application.routes.draw do
  resource :early_access, only: %i[ new create ], path: "early-access"
  # The landing page, and the list of those who asked on it to be let in.
  resource :welcome, only: :show, format: false
  resources :invite_requests, only: %i[ index create ], path: "invites"
  # The small game the landing page shows, and the set player it holds in a frame. The game
  # asks for its player as the static build names it, beside itself: "./player.html".
  resource :town, only: :show, format: false
  get "player.html", to: "players#show", as: :player, format: false
  resource :session
  # An invitation's page: it opens for any browser, says who the invitation is for, and makes
  # the account (JoinsController). The token comes after the # and never in a path.
  resource :join, only: %i[ show create ] do
    post :invitation, action: :lookup
  end
  resource :device, only: %i[ show create destroy ]
  # The name of the account that is signed in, and the invitations the site's owner makes
  # accounts by. "Invites" is the landing page's list, above.
  resource :account, only: :update
  resources :account_invitations, only: %i[ index create destroy ], path: "invitations"
  resources :samples, only: %i[ create destroy ]
  resources :arrangements, only: %i[ index show create update destroy ] do
    # Who a piece is shared with, which is its owner's to see and change. `mine` is the share
    # of whoever asks, which a person it is shared with ends to take the piece off their list:
    # it stands before the shares that go by their number, so it is never taken for one.
    resources :shares, only: %i[ index create destroy ], controller: "piece_shares" do
      delete :mine, on: :collection
    end
    # A shared piece's audio is in its owner's account, and is asked for through the piece by
    # whoever may open it. So is a copy of the piece as a piece of one's own.
    scope module: :pieces do
      resources :takes, only: %i[ index show create ], param: :uid
      resources :sound_files, only: %i[ index show create ], param: :uid
      resource :copy, only: :create
    end
  end
  resources :takes, only: %i[ index show create ], param: :uid
  resources :sound_files, only: %i[ index show create ], param: :uid

  # The desktop app: the page that offers it, its file, and the owner's machine sending a new one.
  resource :download, only: :show
  resources :desktop_builds, only: %i[ show create ] do
    member { put :file }
  end

  namespace :agent do
    resources :turns, only: :create
    resource :key, only: %i[ show create destroy ]
  end

  namespace :soundcloud do
    resource :connection, only: %i[ show create destroy ]
    get "callback", to: "callbacks#show"
    resource :draft, only: :create
    resources :uploads, only: %i[ create show ], param: :uid do
      member do
        put :audio
        post :retry
      end
    end
  end

  # What an account has published: the list with its limits, a piece announced, its file in
  # slices, and one taken down (PublishedPiecesController). A playable piece's file is put
  # where an audio piece's is: the address was named when audio was all there was.
  resources :published_pieces, only: %i[ index create destroy ], path: "published", param: :uid do
    member { put :audio }
  end
  # The public place for published pieces, open to anyone (PublicPiecesController): the list
  # and its older pages, a piece's page, its audio or, for a playable piece, the piece's own
  # file, and its covers. Its name is written here, in that controller's TITLE and in
  # app/frontend/lib/place.ts, and nowhere else.
  scope path: "square", controller: :public_pieces, format: false do
    get "/", action: :index, as: :public_pieces
    get "page/:page", action: :index, as: :public_pieces_page, constraints: { page: /[1-9]\d{0,5}/ }
    constraints slug: /[a-z0-9]+(?:-[a-z0-9]+)*/ do
      get ":slug", action: :show, as: :public_piece
      get ":slug/audio", action: :audio, as: :public_piece_audio
      get ":slug/piece", action: :file, as: :public_piece_file
      get ":slug/cover", action: :cover, as: :public_piece_cover
      get ":slug/cover-small", action: :small_cover, as: :public_piece_small_cover
    end
  end

  # Redirect to localhost from 127.0.0.1 to use same IP address with Vite server
  constraints(host: "127.0.0.1") do
    get "(*path)", to: redirect { |params, req| "#{req.protocol}localhost:#{req.port}/#{params[:path]}" }
  end
  # The front door. A browser that early access has not let in is shown the landing page
  # there; one that has gets the instrument, and finds the landing page at /welcome. A site
  # that is the owner's alone has no landing page in front of it.
  get "/", to: "welcomes#show", as: nil,
    constraints: ->(request) { EarlyAccess.stranger?(request) && !Rails.configuration.x.owner_only }
  root "live#index"

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
