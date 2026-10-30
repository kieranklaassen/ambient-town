# A copy of a piece as a piece of one's own, for whoever may open the piece: a person it is
# shared with, who keeps the copy whatever becomes of the share, and its owner.
class Pieces::CopiesController < ApplicationController
  include AccountEndpoint
  include PieceAccess

  before_action :require_name, if: :member?

  # The answer says which sounds the copy was made without, by the names the piece gives them.
  def create
    copy, left_out = @arrangement.copy_for(Current.user)
    render json: copy.summary.merge(left_out: left_out), status: :created
  end
end
