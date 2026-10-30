# Be sure to restart your server when you modify this file.

# Configure parameters to be partially matched (e.g. passw matches password) and filtered from the log file.
# Use this to limit dissemination of sensitive information.
# See the ActiveSupport::ParameterFilter documentation for supported notations and behaviors.
Rails.application.config.filter_parameters += [
  :passw, :email, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :ssn, :cvv, :cvc
]

# A turn of the agent carries the whole conversation: private, and far too long for a log line.
Rails.application.config.filter_parameters += [ :context, :messages, :tools ]

# SoundCloud's consent comes back with a code that buys the account's tokens and the state that
# says who asked. With the verifier, they are worth as much as a token.
Rails.application.config.filter_parameters += [ :code, :state, :verifier ]

# A pass names one update archive of the Mac app and hands it to whoever shows it, for an hour
# (DesktopBuild#pass). The app's updater sends it in the address, which is what is logged.
Rails.application.config.filter_parameters += [ /\Apass\z/ ]
