class Pond < ApplicationRecord
  # Associations
  belongs_to :creator, class_name: 'User', foreign_key: 'created_by_user_id', optional: true
  has_many :user_ponds, dependent: :destroy
  has_many :users, through: :user_ponds
  has_many :ripples, dependent: :destroy
  has_many :reports, dependent: :nullify
  
  # Moderators
  has_many :moderator_relationships, -> { where(is_moderator: true) }, class_name: 'UserPond'
  has_many :moderators, through: :moderator_relationships, source: :user
  
  # Categories
  CATEGORIES = [
    'Education', 'Entertainment', 'Gaming', 'Technology',
    'Science', 'Sports', 'News', 'Art', 'Music', 'Other'
  ].freeze
  
  # Validations
  validates :name, presence: true, uniqueness: true,
            format: { with: /\A[a-zA-Z0-9_]+\z/, message: 'can only contain letters, numbers, and underscores' },
            length: { minimum: 3, maximum: 50 }
  validates :description, presence: true, length: { maximum: 500 }
  validates :category, inclusion: { in: CATEGORIES }, allow_nil: true
  validates :rules, length: { maximum: 2000 }, allow_blank: true
  
  # Scopes
  scope :by_category, ->(cat) { where(category: cat) }
  
  # Use name in URLs instead of ID
  def to_param
    name
  end
  
  # Check user's role in the pond
  def user_role(user)
    return nil unless user
    user_pond = user_ponds.find_by(user: user)
    user_pond&.role || 'visitor'
  end
  
  # Check if user can post in this pond
  def can_post?(user)
    return false unless user
    return false if user_ponds.find_by(user: user)&.is_banned
    true
  end
  
  # Check if user is a moderator
  def moderator?(user)
    return false unless user
    moderators.include?(user)
  end
  
  # Check if user can moderate (creator or moderator)
  def can_moderate?(user)
    return false unless user
    creator == user || moderator?(user)
  end
end
