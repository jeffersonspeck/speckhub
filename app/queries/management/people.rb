module Management
  class People
    def self.for_company(company)
      company.company_users.accepted
        .joins(:user)
        .includes(:user, :company_role)
        .order("users.name ASC")
    end
  end
end
