class PasswordResetToken < ApplicationRecord
  belongs_to :user
  
  before_create :generate_token
  before_create :set_expiry
  
  scope :valid, -> { where(used: false).where('expires_at > ?', Time.current) }
  
  def expired?
    expires_at < Time.current
  end
  
  def valid_token?
    !used && !expired?
  end
  
  def mark_as_used!
    update!(used: true)
  end
  
  private
  
  def generate_token
    loop do
      self.token = SecureRandom.random_number(1000000).to_s.rjust(6, '0')
      break unless PasswordResetToken.exists?(token: token)
    end
  end
  
  def set_expiry
    self.expires_at = 15.minutes.from_now
  end
end