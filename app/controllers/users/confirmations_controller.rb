module Users
  class ConfirmationsController < Devise::ConfirmationsController
    # Mail clients (notably Apple Mail's "Mail Privacy Protection") prefetch every link in an
    # email in the background before the user opens it, which silently confirms the account
    # through this very GET request. When the user later taps the link themselves, Devise's
    # default behavior treats the already-confirmed token as an error ("already confirmed"),
    # even though the account is in fact fine. Here, finding a real, already-confirmed account
    # for this token is treated as success instead, so a prefetch never blocks the real click.
    def show
      self.resource = resource_class.find_by(confirmation_token: params[:confirmation_token])

      if resource && resource.confirmed? && !resource.pending_reconfirmation?
        set_flash_message!(:notice, :confirmed)
        return respond_with_navigational(resource) { redirect_to after_confirmation_path_for(resource_name, resource) }
      end

      super
    end
  end
end
