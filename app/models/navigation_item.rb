class NavigationItem
  Definition = Struct.new(:key, :icon, :label_key, :path_method, :requires_company, :company_arg, keyword_init: true)

  ITEMS = [
    Definition.new(key: "journey", icon: "fa-route", label_key: "app.navigation.journey_center", path_method: :journey_path),
    Definition.new(key: "my_profile", icon: "fa-address-card", label_key: "app.navigation.my_profile", path_method: :my_profile_path),
    Definition.new(key: "curriculum", icon: "fa-id-card", label_key: "app.navigation.curriculum", path_method: :curriculum_items_path),
    Definition.new(key: "journey_categories", icon: "fa-tags", label_key: "platform_organization.navigation.journey_categories", path_method: :journey_categories_path),
    Definition.new(key: "my_certificates", icon: "fa-award", label_key: "app.navigation.my_certificates", path_method: :my_certificates_path),
    Definition.new(key: "research_portfolios", icon: "fa-folder-tree", label_key: "platform_organization.navigation.research_projects", path_method: :research_portfolios_path),
    Definition.new(key: "research_projects", icon: "fa-microscope", label_key: "app.navigation.research", path_method: :research_projects_path),
    Definition.new(key: "radar_items", icon: "fa-satellite-dish", label_key: "radar.title", path_method: :radar_items_path),
    Definition.new(key: "research_contributors_mine", icon: "fa-user-check", label_key: "research_collaboration.mine.navigation", path_method: :mine_research_contributors_path),
    Definition.new(key: "delphi_mine", icon: "fa-people-arrows", label_key: "journey.research.delphi.mine.title", path_method: :mine_delphi_studies_path),
    Definition.new(key: "reading_circles_mine", icon: "fa-book-open-reader", label_key: "reading_circles.mine.title", path_method: :mine_reading_circles_path),
    Definition.new(key: "discussions", icon: "fa-comments", label_key: "app.navigation.discussions", path_method: :discussions_path),
    Definition.new(key: "timeline", icon: "fa-stream", label_key: "app.navigation.timeline", path_method: :timeline_path),
    Definition.new(key: "discover", icon: "fa-compass", label_key: "journey.discover.title", path_method: :discover_path),
    Definition.new(key: "events_public", icon: "fa-calendar-days", label_key: "app.navigation.explore_events", path_method: :events_public_path),
    Definition.new(key: "membership_mine", icon: "fa-user-check", label_key: "membership_workspace.navigation", path_method: :mine_company_users_path),
    Definition.new(key: "companies", icon: "fa-building-circle-check", label_key: "app.navigation.institutions", path_method: :companies_path),
    Definition.new(key: "company_users", icon: "fa-user-group", label_key: "app.navigation.institutional_links", path_method: :company_users_path, requires_company: true),
    Definition.new(key: "company_roles", icon: "fa-id-badge", label_key: "app.navigation.institution_roles", path_method: :company_roles_path, requires_company: true),
    Definition.new(key: "company_relationships", icon: "fa-sitemap", label_key: "app.navigation.institution_structure", path_method: :company_relationships_path, requires_company: true),
    Definition.new(key: "company_events", icon: "fa-calendar-check", label_key: "app.navigation.events", path_method: :company_events_path, requires_company: true, company_arg: true),
    Definition.new(key: "event_participants", icon: "fa-users", label_key: "app.navigation.registrations", path_method: :event_participants_path, requires_company: true),
    Definition.new(key: "certificate_templates", icon: "fa-file-signature", label_key: "app.navigation.certificate_templates", path_method: :certificate_templates_path, requires_company: true),
    Definition.new(key: "certificate_elements", icon: "fa-shapes", label_key: "app.navigation.elements", path_method: :certificate_elements_path, requires_company: true),
    Definition.new(key: "company_links", icon: "fa-link", label_key: "app.navigation.links_qr", path_method: :company_links_path, requires_company: true, company_arg: true),
    Definition.new(key: "company_radar", icon: "fa-satellite-dish", label_key: "app.navigation.company_radar", path_method: :company_radar_items_path, requires_company: true, company_arg: true)
  ].freeze

  def self.keys
    ITEMS.map(&:key)
  end

  def self.find(key)
    ITEMS.find { |item| item.key == key }
  end
end
