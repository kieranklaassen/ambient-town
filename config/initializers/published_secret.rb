# Production does not start on the secret_key_base that git history gives away (see PublishedSecret).
Rails.application.config.after_initialize do
  PublishedSecret.refuse(Rails.application.secret_key_base) if Rails.env.production?
end
