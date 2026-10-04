# An Anthropic API key of the account's own, which the agent asks its model with in place of
# the server's. An account has one at most. It is encrypted where it is stored and never leaves
# the server: of the key, the page is shown how it ends.
class Agent::Key < ApplicationRecord
  # A key as the Claude Console hands one out, and no longer than any of them is.
  SHAPE = /\Ask-ant-[A-Za-z0-9_-]{8,500}\z/
  # A Claude Code login, or the token that renews one. Anthropic keeps those for Claude Code
  # and its own apps, so one is never kept here, whoever gives it.
  LOGIN = /\Ask-ant-o[ar]t/
  # A Console admin key manages an organisation and cannot ask a model anything.
  ADMIN = /\Ask-ant-admin/

  belongs_to :user

  encrypts :api_key

  validate :api_key_can_ask_a_model
  before_save { self.ending = api_key.last(4) }

  # Keeps what the person gave as their account's key, in place of any it had, and answers the
  # key with why not in its errors when it was not kept.
  #
  # The row is replaced, never updated: an update reads the old key to compare it, and one
  # encrypted under a secret the server no longer has cannot be read.
  def self.keep(user:, api_key:)
    new(user: user, api_key: api_key.to_s.strip).tap do |key|
      next unless key.valid?

      transaction do
        where(user_id: user.id).delete_all
        key.save!
      end
      user.association(:agent_key).reset
    end
  end

  def self.forget(user)
    where(user_id: user.id).delete_all
    user.association(:agent_key).reset
  end

  # The end of the key, to tell one from another by; the rest is never shown.
  def hint
    "…#{ending}"
  end

  private
    def api_key_can_ask_a_model
      given = api_key.to_s

      if given.match?(LOGIN)
        errors.add :api_key, "That is a Claude Code login, not an API key. It is not used here."
      elsif given.match?(ADMIN)
        errors.add :api_key, "That is an admin key. It cannot ask a model anything."
      elsif !given.match?(SHAPE)
        errors.add :api_key, "That is not an Anthropic API key. One starts with sk-ant-."
      end
    end
end
