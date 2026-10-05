# One password in front of the whole site while it is in early access. It is not
# an account: it decides who reaches the page at all, and what the server keeps
# still takes a sign-in. A sign-in says more than the password does, so a
# browser that is signed in is not asked for it.
module EarlyAccess
  class << self
    def required?
      password.present?
    end

    def unlocked_by?(attempt)
      required? && ActiveSupport::SecurityUtils.secure_compare(attempt.to_s, password)
    end

    # What a browser keeps once it has unlocked the site. It is made from the
    # password, so a new password asks everyone again.
    def pass
      OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, password)
    end

    def pass?(value)
      required? && ActiveSupport::SecurityUtils.secure_compare(value.to_s, pass)
    end

    # A browser at the front door that has not been let in. A request that signs itself is
    # a device, not a visitor, and is the gate's to answer. A browser that is signed in is
    # let in as one that gave the password is.
    def stranger?(request)
      required? && !pass?(request.cookie_jar.signed[:early_access]) && request.authorization.blank? && !signed_in?(request)
    end

    private
      def password
        Rails.configuration.x.early_access_password
      end

      def signed_in?(request)
        id = request.cookie_jar.signed[:session_id]
        id.present? && Session.exists?(id: id)
      end
  end
end
