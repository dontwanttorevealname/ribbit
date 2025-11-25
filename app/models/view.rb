class View < ApplicationRecord
  belongs_to :user
  belongs_to :ripple
  
  # Validations
  validates :user_id, uniqueness: { scope: :ripple_id }
end
