class PondsController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show, :check_name]
  before_action :set_pond, only: [:show, :edit, :update, :destroy, :join, :leave]
  
  def index
    @ponds = Pond.includes(:users, :ripples)
    
    # Filter by category if specified
    @ponds = @ponds.where(category: params[:category]) if params[:category].present?
    
    # Apply sorting
    @ponds = case params[:sort]
             when 'popular'
               @ponds.left_joins(:users).group(:id).order(Arel.sql('COUNT(users.id) DESC'))
             when 'new'
               @ponds.order(created_at: :desc)
             else
               @ponds.order(created_at: :desc)
             end
  end

  def show
    @sort = params[:sort] || 'hot'
    
    @ripples = case @sort
    when 'new'
      @pond.ripples.includes(:user).recent
    when 'top'
      @pond.ripples.includes(:user)
           .order(Arel.sql('(upvote_count - downvote_count) DESC'))
    when 'hot'
      @pond.ripples.includes(:user)
           .where('created_at > ?', 7.days.ago)
           .order(Arel.sql('(upvote_count - downvote_count) * (1.0 / (EXTRACT(EPOCH FROM (NOW() - created_at)) / 3600 + 2)) DESC'))
    else
      @pond.ripples.includes(:user).recent
    end
    
    @is_member = user_signed_in? && current_user.ponds.include?(@pond)
  end

  def new
    @pond = Pond.new
  end

  def create
    @pond = Pond.new(pond_params)
    @pond.creator = current_user
    
    if @pond.save
      # Automatically join the pond as owner
      @pond.user_ponds.create(user: current_user, role: 'owner')
      redirect_to @pond, notice: 'Pond was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
    unless @pond.creator == current_user
      redirect_to @pond, alert: 'Not authorized to edit this pond.'
    end
  end
  
  def update
    unless @pond.creator == current_user
      redirect_to @pond, alert: 'Not authorized to edit this pond.'
      return
    end
    
    if @pond.update(pond_params)
      redirect_to @pond, notice: 'Pond was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def join
    unless current_user.ponds.include?(@pond)
      current_user.ponds << @pond
      redirect_to @pond, notice: 'Successfully joined the pond!'
    else
      redirect_to @pond, alert: 'You are already a member of this pond.'
    end
  end

  def leave
    if current_user.ponds.include?(@pond)
      current_user.ponds.delete(@pond)
      redirect_to @pond, notice: 'You have left the pond.'
    else
      redirect_to @pond, alert: 'You are not a member of this pond.'
    end
  end
  
  def destroy
    unless @pond.creator == current_user || current_user&.admin?
      redirect_to ponds_path, alert: 'Not authorized to delete this pond.'
      return
    end
    
    @pond.destroy
    redirect_to ponds_path, notice: 'Pond was successfully deleted.'
  end
  
  def check_name
    name = params[:name]
    
    if name.blank?
      render json: { available: false, message: "Name can't be blank" }
    elsif name.length < 3
      render json: { available: false, message: "Name is too short" }
    elsif name.length > 50
      render json: { available: false, message: "Name is too long" }
    elsif name !~ /\A[a-zA-Z0-9_]+\z/
      render json: { available: false, message: "Invalid characters" }
    elsif Pond.exists?(name: name)
      render json: { available: false, message: "Name already taken" }
    else
      render json: { available: true, message: "Name available" }
    end
  end
  
  private
  
  def set_pond
    @pond = Pond.find_by!(name: params[:id])
  end
  
  def pond_params
    params.require(:pond).permit(:name, :description, :category, :rules)
  end
end
