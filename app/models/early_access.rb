# One password in front of the whole site while it is in early access. It is not
# an account: it decides who reaches the page at all, and what the server keeps
# is still the owner's alone.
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
    # a device, not a visitor, and is the gate's to answer.
    def stranger?(request)
      required? && !pass?(request.cookie_jar.signed[:early_access]) && request.authorization.blank?
    end

    private
      def password
        Rails.configuration.x.early_access_password
      end
  end
end
