class Comment < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :ripple, counter_cache: :comments_count
  belongs_to :parent, class_name: 'Comment', optional: true
  has_many :replies, class_name: 'Comment', foreign_key: :parent_id, dependent: :destroy
  has_many :votes, as: :voteable, dependent: :destroy
  has_many :reports, as: :reported, dependent: :destroy
  
  # Validations
  validates :content, presence: true, length: { maximum: 5000 }
  validate :nesting_depth_limit
  
  # Scopes
  scope :root_comments, -> { where(parent_id: nil) }
  scope :by_best, -> { order(Arel.sql('(upvote_count - downvote_count) DESC')) }
  scope :by_new, -> { order(created_at: :desc) }
  scope :recent, -> { order(created_at: :desc) }
  
  # Callbacks
  before_create :set_defaults
  after_create :auto_upvote
  
  def depth
    ancestors.count
  end
  
  def ancestors
    result = []
    current = parent
    while current
      result << current
      current = current.parent
    end
    result
  end
  
  def score
    (upvote_count || 0) - (downvote_count || 0)
  end
  
  def vote_by(user)
    return nil unless user
    votes.find_by(user: user)
  end
  
  def upvoted_by?(user)
    vote_by(user)&.vote_type == 1
  end
  
  def downvoted_by?(user)
    vote_by(user)&.vote_type == -1
  end
  
  private
  
  def nesting_depth_limit
    if depth > 5
      errors.add(:parent, "Maximum nesting depth exceeded")
    end
  end
  
  def set_defaults
    self.upvote_count ||= 1  # Start with 1 for auto-upvote
    self.downvote_count ||= 0
    self.is_deleted ||= false
  end
  
  def auto_upvote
    votes.create(user: user, vote_type: 1)
  end
end
