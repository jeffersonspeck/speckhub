class AddSlugToCompanies < ActiveRecord::Migration[8.1]
  def up
    add_column :companies, :slug, :string

    Company.reset_column_information
    used_slugs = []
    Company.find_each do |company|
      base = company.name.to_s.parameterize.presence || "instituicao"
      candidate = base
      suffix = 2
      while used_slugs.include?(candidate)
        candidate = "#{base}-#{suffix}"
        suffix += 1
      end
      used_slugs << candidate
      company.update_column(:slug, candidate)
    end

    change_column_null :companies, :slug, false
    add_index :companies, :slug, unique: true
  end

  def down
    remove_index :companies, :slug
    remove_column :companies, :slug
  end
end
