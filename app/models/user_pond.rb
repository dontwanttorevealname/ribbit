class UserPond < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :pond
  
  # Validations
  validates :user_id, uniqueness: { scope: :pond_id }
  
  # Callbacks
  after_create :increment_member_count
  after_destroy :decrement_member_count
  
  # Scopes
  scope :members, -> { where(is_banned: [false, nil]) }
  scope :banned, -> { where(is_banned: true) }
  scope :moderators, -> { where(role: ['moderator', 'owner']) }
  
  private
  
  def increment_member_count
    pond.increment!(:member_count) unless is_banned
  end
  
  def decrement_member_count
    pond.decrement!(:member_count) unless is_banned
  end
end