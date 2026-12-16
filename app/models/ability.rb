# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    return load_for_guest unless user
    return can(:manage, :all) if user.admin?
    return load_for_master(user) if user.master?
    return load_for_global_viewer if user.global_viewer?

    load_for_user(user)
  end

  private

  def load_for_guest
    can :validate, Certificate
    can :redirect, Link
  end

  def load_for_global_viewer
    can :read, :all
    can %i[view list], :all
    can :select_company, :home
    can %i[events_public event_details], Event
    can :validate, Certificate
    can :qrcode, Link
    can :redirect, Link
  end

  def load_for_master(user)
    can :manage, :all
    cannot :toggle_active, User do |target|
      target == user || target.admin? || target.master?
    end
  end

  def load_for_user(user)
    can :select_company, :home
    can %i[events_public event_details], Event
    can :validate, Certificate
    can :redirect, Link

    can :manage, JourneyProfile, user_id: user.id
    can :manage, JourneyCategory, user_id: user.id
    can :manage, ResearchPortfolio, user_id: user.id
    can :manage, ResearchProject, user_id: user.id
    can :manage, RadarItem, user_id: user.id, company_id: nil
    { view: :view, list: :list, create: :edit, update: :edit, destroy: :delete }.each do |action, permission|
      can action, RadarItem do |item|
        user.company_permission?(item.company, "radar", permission)
      end
    end
    can :manage, CurriculumItem, user_id: user.id
    can :manage, Follow, follower_id: user.id
    can :read, JourneyProfile, public: true
    can :read, ResearchProject, visibility: ResearchProject.visibilities[:public_record]
    can :read, CurriculumItem, visibility: CurriculumItem.visibilities[:public_record]

    can :create, Company
    can :create, ContributorRole
    can :request_membership, Company, active: true
    can :read, Company do |company|
      user.access_to_company?(company)
    end
    can :update, Company do |company|
      company.created_by == user.id || user.company_permission?(company, "company_settings", :edit)
    end
    can :destroy, Company do |company|
      company.created_by == user.id || user.company_permission?(company, "company_settings", :delete)
    end
    can :transfer_ownership, Company do |company|
      company.created_by == user.id
    end

    # Event: create stays open to any accepted member (unchanged); update/destroy/toggle
    # additionally honor the routine permission on top of the existing creator-or-owner rule.
    can :view, Event do |event|
      (event.public? && event.published?) || user.access_to_company?(event.company)
    end
    can :list, Event do |event|
      user.company_permission?(event.company, "events", :list)
    end
    can :create, Event do |event|
      event.company.present? && user.access_to_company?(event.company)
    end
    can %i[update toggle_publish toggle_finish], Event do |event|
      next false unless event.company.present? && user.access_to_company?(event.company)

      event.created_by == user.id || user.company_permission?(event.company, "events", :edit)
    end
    can :destroy, Event do |event|
      next false unless event.company.present? && user.access_to_company?(event.company)

      event.created_by == user.id || user.company_permission?(event.company, "events", :delete)
    end

    can :create, EventParticipant do |participant|
      event = participant.event
      event.present? && ((event.public? && event.published?) || user.access_to_company?(event.company))
    end
    can %i[read update destroy upload_attachments remove_attachment generate_certificate], EventParticipant do |participant|
      event = participant.event
      participant.user_id == user.id || (event&.company.present? && user.access_to_company?(event.company))
    end
    can :toggle_approval, EventParticipant do |participant|
      event = participant.event
      event&.company.present? && user.access_to_company?(event.company)
    end

    can :view, Certificate do |certificate|
      certificate.event&.company.present? && user.company_permission?(certificate.event.company, "certificates", :view)
    end
    can %i[create update], Certificate do |certificate|
      certificate.event&.company.present? && user.company_permission?(certificate.event.company, "certificates", :edit)
    end
    can :destroy, Certificate do |certificate|
      certificate.event&.company.present? && user.company_permission?(certificate.event.company, "certificates", :delete)
    end

    can :view, CertificateTemplate do |template|
      template.company.present? && user.company_permission?(template.company, "certificate_templates", :view)
    end
    can :list, CertificateTemplate do |template|
      user.company_permission?(template.company, "certificate_templates", :list)
    end
    can %i[create update], CertificateTemplate do |template|
      template.company.present? && user.company_permission?(template.company, "certificate_templates", :edit)
    end
    can :destroy, CertificateTemplate do |template|
      template.company.present? && user.company_permission?(template.company, "certificate_templates", :delete)
    end

    can :read, CertificateElement
    can :view, Link do |link|
      link.company.present? && user.company_permission?(link.company, "links", :view)
    end
    can :list, Link do |link|
      user.company_permission?(link.company, "links", :list)
    end
    can %i[create update], Link do |link|
      link.company.present? && user.company_permission?(link.company, "links", :edit)
    end
    can :destroy, Link do |link|
      link.company.present? && user.company_permission?(link.company, "links", :delete)
    end
    can :qrcode, Link do |link|
      link.company.present? && user.company_permission?(link.company, "links", :view)
    end

    can :view, CompanyUser do |company_user|
      company_user.company.present? && user.company_permission?(company_user.company, "company_users", :view)
    end
    can :list, CompanyUser do |company_user|
      user.company_permission?(company_user.company, "company_users", :list)
    end
    can %i[create update], CompanyUser do |company_user|
      company_user.company.present? && user.company_permission?(company_user.company, "company_users", :edit)
    end
    can :destroy, CompanyUser do |company_user|
      company_user.company.present? && user.company_permission?(company_user.company, "company_users", :delete)
    end
    can %i[read accept decline destroy], CompanyUser, user_id: user.id
    can :request_ownership, CompanyUser, user_id: user.id

    can %i[accept decline destroy], ResearchContributor, user_id: user.id

    can :view, CompanyRole do |company_role|
      company_role.company.present? && user.company_permission?(company_role.company, "company_roles", :view)
    end
    can :list, CompanyRole do |company_role|
      user.company_permission?(company_role.company, "company_roles", :list)
    end
    can %i[create update toggle], CompanyRole do |company_role|
      company_role.company.present? && user.company_permission?(company_role.company, "company_roles", :edit)
    end
    can :destroy, CompanyRole do |company_role|
      company_role.company.present? && user.company_permission?(company_role.company, "company_roles", :delete)
    end

    can :view, CompanyRelationship do |relationship|
      [relationship.parent_company, relationship.child_company].compact.any? { |company| user.company_permission?(company, "company_relationships", :view) }
    end
    can :list, CompanyRelationship do |relationship|
      [relationship.parent_company, relationship.child_company].compact.any? { |company| user.company_permission?(company, "company_relationships", :list) }
    end
    can %i[create accept decline], CompanyRelationship do |relationship|
      [relationship.parent_company, relationship.child_company].compact.any? { |company| user.company_permission?(company, "company_relationships", :edit) }
    end
    can :destroy, CompanyRelationship do |relationship|
      [relationship.parent_company, relationship.child_company].compact.any? { |company| user.company_permission?(company, "company_relationships", :delete) }
    end
  end
end
