class PasswordResetEmailJob < ApplicationJob
  queue_as :default

  def perform(password_reset_token_id)
    password_reset_token = PasswordResetToken.find(password_reset_token_id)
    
    # Only send if the token is still valid
    if password_reset_token.valid_token?
      PasswordResetMailer.reset_code_email(password_reset_token).deliver_now
    end
  rescue ActiveRecord::RecordNotFound
    Rails.logger.error "PasswordResetToken with ID #{password_reset_token_id} not found"
  end
end