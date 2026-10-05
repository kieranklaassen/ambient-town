# The desktop app's page is no page of this site. It is served from
# app://ambient-live (desktop/main.mjs) and opens its socket to /cable itself,
# so that is the Origin its handshake names. Action Cable takes a socket from
# this site's own pages and from the origins listed here, and refuses every
# other: the app's origin is added to what is already allowed, in every
# environment, and the rule stays on.
#
# An origin is no sign-in. The connection still asks that socket for the
# device token the app signed in for (ApplicationCable::Connection).
#
# Added once the app has started, so that it comes after Action Cable has
# taken its own settings, whichever was read first: in development those
# include every page on localhost, which a plain assignment here would drop.
Rails.application.config.after_initialize do
  ActiveSupport.on_load(:action_cable) do
    self.allowed_request_origins = Array(allowed_request_origins) | [ "app://ambient-live" ]
  end
end
