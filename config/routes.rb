Rails.application.routes.draw do
  # The radio's own address (RadioAddress): the site's host name with "radio." before it.
  # There the radio is the front page. What its page asks for where it stands (its list, the
  # audio and the covers of the pieces) goes on to the routes below, and every other address
  # is sent to the same one at the site's own host. These come first, so nothing below
  # answers at the radio's address but what is let through here. The last of them asks
  # RadioAddress for itself: a route's own constraint takes the place of the block's. While
  # early access asks for the code, the radio's page is found at the site's own host, where
  # the code is given and kept (RadiosController).
  constraints RadioAddress do
    get "/", to: "radios#show", as: nil, format: false
    get "radio", to: redirect("/", status: 302), as: nil, format: false
  end
  match "*anything", via: :all, as: nil, format: false, constraints: ->(request) { RadioAddress.elsewhere?(request) },
    to: redirect(status: 302) { |_params, request| "#{RadioAddress.site(request)}#{request.fullpath}" }

  resource :early_access, only: %i[ new create ], path: "early-access"
  # The landing page, and the list of those who left an address on it for an invite.
  resource :welcome, only: :show, format: false
  # The picture a link's preview shows of the landing page, the Square and the radio, at the
  # address it had as a file in public/: the app answers it, so it is behind the code too.
  get "welcome.jpg", to: "welcome_pictures#show", as: :welcome_picture, format: false
  resources :invite_requests, only: %i[ index create ], path: "invites"
  # The small game the landing page shows, and the set player it holds in a frame. The game
  # asks for its player as the static build names it, beside itself: "./player.html".
  resource :town, only: :show, format: false
  get "player.html", to: "players#show", as: :player, format: false
  # The picture of a piece in a window of its own, which the instrument opens for a second
  # screen: named as the static build names it, where the instrument there finds it beside itself.
  get "screen.html", to: "screens#show", as: :screen, format: false
  resource :session
  # Sign in with Every, where its client is set up (Every.sign_in?): the press, and the return.
  post "every/sign-in", to: "every/sign_ins#create", as: :every_sign_in
  get "every/callback", to: "every/sign_ins#callback", as: :every_callback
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
  # The same library as a page or the desktop app asks for it with `fetch`: its list, a sound
  # added or taken out, and a sound's audio (LibrarySoundsController).
  resources :library_sounds, only: %i[ index create destroy ], path: "library" do
    member { get :audio }
  end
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

  # The desktop app: the page that offers it, what a copy of the app asks to find out whether
  # there is a newer build (a feed, answered in JSON whatever it is asked for as), its files,
  # and the owner's machine sending a new one.
  resource :download, only: :show
  resource :desktop_update, only: :show, format: false, defaults: { format: :json }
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

  # The exports an account keeps (ExportsController): the list with its limits, a file
  # announced, its bytes put after it in slices, its audio handed back, and one deleted.
  resources :exports, only: %i[ index create destroy ], param: :uid do
    member do
      put :audio
      get :audio, action: :download
    end
  end

  # What an account has published: the list with its limits, a piece announced, its file in
  # slices, and one taken down (PublishedPiecesController). A playable piece's file is put
  # where an audio piece's is: the address was named when audio was all there was. One with
  # audio beside it has that put there, and its own file at `piece`. `mine` is what the
  # public place's own pages ask, of whoever is looking: which pieces are theirs to delete
  # there. It answers a visitor who is not signed in too, with none.
  resources :published_pieces, only: %i[ index create destroy ], path: "published", param: :uid do
    get :mine, on: :collection
    member do
      put :audio
      put :piece
    end
  end
  # The public place for published pieces (PublicPiecesController), which asks for no
  # sign-in: the list and its older pages, a piece's page, its audio or, for a playable
  # piece, the piece's own file, and its covers. Its name is written here, in that
  # controller's TITLE and in app/frontend/lib/place.ts, and nowhere else.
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

  # The radio (RadiosController): a page that plays every piece on the public place, one into
  # the next, and the list of them, which the page asks for again while it plays.
  scope path: "radio", controller: :radios, format: false do
    get "/", action: :show, as: :radio
    get "pieces", action: :pieces, as: :radio_pieces
  end

  # Redirect to localhost from 127.0.0.1 to use same IP address with Vite server
  constraints(host: "127.0.0.1") do
    get "(*path)", to: redirect { |params, req| "#{req.protocol}localhost:#{req.port}/#{params[:path]}" }
  end
  # The front door is the instrument. A browser that early access has not let in is sent
  # from there to the page that asks for the code, as it is from every other page
  # (EarlyAccessGate). The landing page is at /welcome, behind the code with the rest.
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
