class PasswordResetMailer < ApplicationMailer
  default from: "Ribbit <#{ENV['GMAIL_USERNAME'] || 'noreply@ribbit.com'}>"
  
  def reset_code_email(password_reset_token)
    @user = password_reset_token.user
    @reset_code = password_reset_token.token
    @expires_at = password_reset_token.expires_at
    
    mail(
      to: @user.email,
      subject: 'Ribbit - Password Reset Code'
    )
  end
end