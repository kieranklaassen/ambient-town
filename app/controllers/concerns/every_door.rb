# What the two ways in through Every share (Every::ArrivalsController for a new person,
# Every::SignInsController and Every::CallbacksController for a member): the door is there
# only while it is on, a browser already inside has no use for it, and one it lets in holds
# what the site's code gives and nothing more. It never signs in to an account here, and
# never makes one.
module EveryDoor
  extend ActiveSupport::Concern

  # What the landing page's forms say with a post, as its code's form does, so a sentence
  # comes back to them there. Anything else is the page that asks for the code.
  LANDING_PAGE = EarlyAccessesController::LANDING_PAGE
  CODE_PAGE = "code"

  # The door's place on the landing page: a full page load would show the top of the page,
  # with the sentence out of view below it.
  PLACE = "door"

  class_methods do
    # The actions that are the door itself. They stand in front of early access and of the
    # sign-in, as the code's own page does, and answer only while the door is on.
    def stands_at_the_door(**options)
      allow_without_early_access(**options)
      allow_unauthenticated_access(**options)
      before_action :require_door, **options
      before_action :send_on_if_inside, **options
    end
  end

  private
    def require_door
      head :not_found unless Every.door?
    end

    # A browser the code, an account's sign-in or the door has already let in goes to the
    # instrument: Every is asked nothing for it, and the list gets no entry.
    def send_on_if_inside
      redirect_to root_url if early_access?
    end

    def from_landing_page?
      params[:from] == LANDING_PAGE
    end

    # A browser says where a form was sent from. One that says nothing is taken at its word,
    # as Rails takes it where it asks for a token. The door's forms carry no token: the
    # landing page sends no cookie to keep one by, and there is no account behind the door
    # for another site to borrow.
    def require_this_site
      head :forbidden unless request.origin.nil? || request.origin == request.base_url
    end

    # Writes the entry, then lets the browser in as the site's code does, then sends it to the
    # page the gate remembered or to the instrument. An address the list will not keep lets
    # nobody in, and answers false.
    def let_in(email_address, kind)
      return false unless EveryArrival.note(email_address, kind).persisted?

      grant_early_access
      redirect_to session.delete(:return_to_after_early_access) || root_url
      true
    end

    # Back to the page the visitor was on, with one sentence: by the email field or by the
    # "Sign in with Every" button. The sentences are constants, so the landing page keeps one
    # rendering for each and never one for each visitor.
    def turn_away(sentence, by:, on_landing_page:)
      redirect_to on_landing_page ? root_url(anchor: PLACE) : new_early_access_path, inertia: { errors: { by => sentence } }
    end
end
