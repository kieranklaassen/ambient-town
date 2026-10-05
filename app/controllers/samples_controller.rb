class SamplesController < ApplicationController
  def create
    sample = Current.user.samples.new(sample_params)

    if sample.save
      redirect_to root_path
    else
      redirect_to root_path, inertia: { errors: sample.errors.to_hash(true) }
    end
  rescue SystemCallError, ActiveStorage::IntegrityError
    # The row is written before the bytes are. Where the disk would not take the bytes the row
    # goes again, as a take's does (AccountEndpoint#not_stored): left there, the library would
    # list a sound that nobody can fetch.
    sample.destroy if sample&.persisted?
    redirect_to root_path, inertia: { errors: { audio_file: AccountEndpoint::NOT_STORED } }
  end

  def destroy
    Current.user.samples.find(params[:id]).destroy!
    redirect_to root_path
  end

  private
    # The page shows its upload form to someone signed out as well; this says
    # why nothing was uploaded, where the form shows its errors.
    def request_authentication
      return super if owner_only?

      redirect_to root_path, inertia: { errors: { audio_file: "Sign in to upload to your library." } }
    end

    def sample_params
      params.permit(:name, :audio_file)
    end
end
