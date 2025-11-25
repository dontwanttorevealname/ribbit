class Ripple < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :pond
  has_many :comments, dependent: :destroy
  has_many :votes, as: :voteable, dependent: :destroy
  has_many :views, dependent: :destroy
  has_many :viewers, through: :views, source: :user
  has_many :reports, as: :reported, dependent: :destroy
  
  # Validations
  validates :title, presence: true, length: { maximum: 300 }
  validates :content, presence: true
  validate :content_character_count
  validates :pond, presence: true
  validates :user, presence: true
  
  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :hot, -> { where('created_at > ?', 7.days.ago).order(Arel.sql('(upvote_count - downvote_count) DESC')) }
  
  # Callbacks
  before_create :set_defaults
  after_create :auto_upvote
  
  def author_username
    user.username
  end
  
  def pond_name
    pond.name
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
  
  def content_character_count
    if content.present?
      # Count characters excluding spaces
      char_count = content.gsub(/\s/, '').length
      if char_count > 1500
        errors.add(:content, "cannot exceed 1500 characters excluding spaces (currently #{char_count} characters)")
      end
    end
  end
  
  def set_defaults
    self.view_count ||= 0
    self.upvote_count ||= 1  # Start with 1 for auto-upvote
    self.downvote_count ||= 0
    self.comments_count ||= 0
    self.is_pinned ||= false
    self.is_locked ||= false
  end
  
  def auto_upvote
    votes.create(user: user, vote_type: 1)
  end
end
