module Users
  class SessionsController < Devise::SessionsController
    private

    # Devise registers both `format.all` and Turbo Stream in the same
    # respond_to block. Rails 8.1 rejects that ambiguous match, so select the
    # response explicitly.
    def respond_to_on_destroy(non_navigational_status: :no_content)
      if is_navigational_format?
        redirect_to after_sign_out_path_for(resource_name), status: Devise.responder.redirect_status
      else
        head non_navigational_status
      end
    end
  end
end