class Vote < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :voteable, polymorphic: true
  
  # Validations
  validates :vote_type, inclusion: { in: [-1, 1] }
  validates :user_id, uniqueness: { scope: [:voteable_type, :voteable_id] }
  
  # Scopes
  scope :upvotes, -> { where(vote_type: 1) }
  scope :downvotes, -> { where(vote_type: -1) }
  
  # Callbacks
  after_create :update_voteable_counts
  after_update :update_voteable_counts
  after_destroy :update_voteable_counts
  
  private
  
  def update_voteable_counts
    if voteable.respond_to?(:upvote_count) && voteable.respond_to?(:downvote_count)
      voteable.update_columns(
        upvote_count: voteable.votes.upvotes.count,
        downvote_count: voteable.votes.downvotes.count
      )
    end
  end
end
