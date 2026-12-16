class AddConsentTermsToDelphiStudies < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_studies, :consent_terms, :text
  end
end
