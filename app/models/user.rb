class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable
  
  # Associations
  has_many :created_ponds, class_name: 'Pond', foreign_key: 'created_by_user_id', dependent: :nullify
  has_many :user_ponds, dependent: :destroy
  has_many :ponds, through: :user_ponds
  has_many :moderated_pond_relationships, -> { where(is_moderator: true) }, class_name: 'UserPond'
  has_many :moderated_ponds, through: :moderated_pond_relationships, source: :pond
  has_many :ripples, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :votes, dependent: :destroy
  has_many :views, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :submitted_reports, as: :reporter, class_name: 'Report', dependent: :destroy
  has_many :password_reset_tokens, dependent: :destroy
  
  # Validations
  validates :username, presence: true, uniqueness: true, 
            length: { minimum: 3, maximum: 30 },
            format: { with: /\A[a-zA-Z0-9_]+\z/, message: 'can only contain letters, numbers, and underscores' }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :description, length: { maximum: 500 }
  validates :bio, length: { maximum: 1000 }, allow_blank: true
  validates :password, presence: true, length: { minimum: 6 }, confirmation: true, on: :create
  validates :password, length: { minimum: 6 }, confirmation: true, on: :update, allow_blank: true
  validates :password_confirmation, presence: true, on: :create
  
  # Callbacks
  before_create :set_cake_day
  
  # Use username in URLs instead of ID
  def to_param
    username
  end
  
  # Get feed ripples from joined ponds
  def feed_ripples
    Ripple.joins(:pond).where(pond: ponds)
  end
  
  # Calculate total karma
  def total_karma
    (post_karma || 0) + (comment_karma || 0)
  end
  
  # Calculate post karma (sum of scores from all posts)
  def post_karma
    ripples.sum('upvote_count - downvote_count')
  end
  
  # Calculate comment karma (sum of scores from all comments)
  def comment_karma
    comments.sum('upvote_count - downvote_count')
  end
  
  # Admin check
  def admin?
    is_admin == true
  end
  
  private
  
  def set_cake_day
    self.cake_day ||= Date.today
  end
end
