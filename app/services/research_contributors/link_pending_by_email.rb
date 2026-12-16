module ResearchContributors
  class LinkPendingByEmail
    def initialize(user)
      @user = user
    end

    def call
      ResearchContributor.where(user_id: nil).where("LOWER(email) = ?", @user.email.downcase).find_each do |contributor|
        next unless contributor.update(user_id: @user.id, name: @user.name, status: :pending)

        begin
          ResearchContributorMailer.invitation_pending(contributor).deliver_now
        rescue StandardError => e
          Rails.logger.error("LinkPendingByEmail invitation to contributor##{contributor.id} failed: #{e.message}")
        end
      end
    end
  end
end
