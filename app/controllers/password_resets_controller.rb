class PasswordResetsController < ApplicationController
  before_action :redirect_if_authenticated
  
  def new
  end
  
  def create
    email = params[:email]&.downcase&.strip
    
    if email.blank?
      flash.now[:alert] = "Please enter an email address"
      render :new, status: :unprocessable_entity
      return
    end
    
    user = User.find_by(email: email)
    
    if user
      # Invalidate any existing tokens for this user
      user.password_reset_tokens.valid.update_all(used: true)
      
      # Create new token
      token = user.password_reset_tokens.create!
      
      # Send email asynchronously
      PasswordResetEmailJob.perform_later(token.id)
    end
    
    # Always show success message to prevent email enumeration
    redirect_to verify_code_password_resets_path, 
                notice: "If an account exists with that email, we've sent a password reset code."
  end
  
  def verify_code
    # Show form to enter the reset code
  end
  
  def verify
    code = params[:code]&.strip
    email = params[:email]&.downcase&.strip
    
    if code.blank? || email.blank?
      flash.now[:alert] = "Please enter both email and reset code"
      render :verify_code, status: :unprocessable_entity
      return
    end
    
    user = User.find_by(email: email)
    
    if user
      token = user.password_reset_tokens.valid.find_by(token: code)
      
      if token
        session[:password_reset_token_id] = token.id
        redirect_to reset_form_password_resets_path
        return
      end
    end
    
    flash.now[:alert] = "Invalid or expired reset code. Please try again or request a new code."
    render :verify_code, status: :unprocessable_entity
  end
  
  def reset_form
    @token = PasswordResetToken.find_by(id: session[:password_reset_token_id])
    
    unless @token&.valid_token?
      session.delete(:password_reset_token_id)
      redirect_to new_password_reset_path, 
                  alert: "Reset code has expired. Please request a new one."
    end
  end
  
  def reset_password
    @token = PasswordResetToken.find_by(id: session[:password_reset_token_id])
    
    unless @token&.valid_token?
      session.delete(:password_reset_token_id)
      redirect_to new_password_reset_path, 
                  alert: "Reset code has expired. Please request a new one."
      return
    end
    
    user = @token.user
    new_password = params[:password]
    new_password_confirmation = params[:password_confirmation]
    
    if new_password.blank?
      flash.now[:alert] = "Password can't be blank"
      render :reset_form, status: :unprocessable_entity
      return
    end
    
    if new_password.length < 6
      flash.now[:alert] = "Password is too short (minimum is 6 characters)"
      render :reset_form, status: :unprocessable_entity
      return
    end
    
    if new_password != new_password_confirmation
      flash.now[:alert] = "Password confirmation doesn't match"
      render :reset_form, status: :unprocessable_entity
      return
    end
    
    if user.update(password: new_password, password_confirmation: new_password_confirmation)
      @token.mark_as_used!
      session.delete(:password_reset_token_id)
      
      # Sign the user in
      sign_in(user)
      
      redirect_to root_path, notice: "Password successfully reset! You are now logged in."
    else
      flash.now[:alert] = user.errors.full_messages.first
      render :reset_form, status: :unprocessable_entity
    end
  end
  
  private
  
  def redirect_if_authenticated
    redirect_to root_path, notice: "You are already logged in." if user_signed_in?
  end
end