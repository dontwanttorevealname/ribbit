class UsersController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:validate_login]
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :authenticate_user!, only: [:edit, :update, :destroy]
  before_action :correct_user, only: [:edit, :update]
  before_action :admin_only, only: [:destroy]
  
  def show
    @tab = params[:tab] || 'posts'
    
    case @tab
    when 'posts'
      @ripples = @user.ripples.includes(:pond, :votes).recent.limit(20)
    when 'comments'
      @comments = @user.comments.includes(:ripple, :votes).where(is_deleted: false).recent.limit(20)
    when 'ponds'
      @joined_ponds = @user.ponds.includes(:users, :ripples)
      @created_ponds = @user.created_ponds.includes(:users, :ripples)
    end
  end
  
  def edit
  end
  
  def update
    if @user.update(user_params)
      redirect_to user_path(@user), notice: 'Profile updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    username = @user.username
    @user.destroy
    redirect_to root_path, notice: "User #{username} has been deleted."
  end
  
  def check_username
    username = params[:username]
    
    if username.blank?
      render json: { available: false, message: "Username can't be blank" }
    elsif username.length < 3
      render json: { available: false, message: "Username is too short (minimum is 3 characters)" }
    elsif username.length > 30
      render json: { available: false, message: "Username is too long (maximum is 30 characters)" }
    elsif username !~ /\A[a-zA-Z0-9_]+\z/
      render json: { available: false, message: "Username can only contain letters, numbers, and underscores" }
    elsif User.exists?(username: username)
      render json: { available: false, message: "Username is already taken" }
    else
      render json: { available: true, message: "Username is available!" }
    end
  end
  
  def check_email
    email = params[:email]&.downcase&.strip
    
    if email.blank?
      render json: { available: false, message: "Email can't be blank" }
    elsif !email.match?(/\A[^@\s]+@[^@\s]+\.[^@\s]+\z/)
      render json: { available: false, message: "Invalid email format" }
    elsif User.exists?(email: email)
      render json: { available: false, message: "Email is already registered" }
    else
      render json: { available: true, message: "Email is available!" }
    end
  end
  
  def validate_login
    username = params[:username]&.strip
    password = params[:password]
    
    if username.blank? || password.blank?
      render json: { valid: false, message: "Username and password required" }
      return
    end
    
    user = User.find_by(username: username)
    
    if user && user.valid_password?(password)
      render json: { valid: true, message: "Credentials valid" }
    else
      render json: { valid: false, message: "Invalid credentials" }
    end
  end
  
  private
  
  def set_user
    @user = User.find_by!(username: params[:id])
  end
  
  def correct_user
    redirect_to root_path, alert: 'Not authorized' unless @user == current_user
  end
  
  def admin_only
    redirect_to root_path, alert: 'Not authorized' unless current_user&.admin?
  end
  
  def user_params
    params.require(:user).permit(:bio)
  end
end
