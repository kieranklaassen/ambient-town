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

    private
      def password
        Rails.configuration.x.early_access_password
      end
  end
end
