class DelphiStatementEdit < ApplicationRecord
  belongs_to :delphi_statement
  belongs_to :user

  scope :ordered, -> { order(created_at: :desc) }
end
