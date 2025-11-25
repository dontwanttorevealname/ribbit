class RipplesController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_ripple, only: [:show, :edit, :update, :destroy, :vote]
  
  def index
    @sort = params[:sort] || 'hot'
    
    @ripples = case @sort
    when 'new'
      Ripple.includes(:user, :pond).recent
    when 'top'
      Ripple.includes(:user, :pond)
            .order(Arel.sql('(upvote_count - downvote_count) DESC'))
    when 'hot'
      Ripple.includes(:user, :pond)
            .where('created_at > ?', 7.days.ago)
            .order(Arel.sql('(upvote_count - downvote_count) * (1.0 / (EXTRACT(EPOCH FROM (NOW() - created_at)) / 3600 + 2)) DESC'))
    else
      Ripple.includes(:user, :pond).recent
    end
  end

  def show
    # Load root comments with nested associations for efficient rendering
    @comments = @ripple.comments.root_comments
                       .includes(:user, :votes, replies: [:user, :votes, replies: [:user, :votes]])
                       .by_best
    
    # Track unique view if user is logged in and not the author
    if user_signed_in? && @ripple.user != current_user
      view = @ripple.views.find_or_create_by(user: current_user)
      if view.id_previously_changed? # Only increment if it's a new view
        @ripple.increment!(:view_count)
      end
    end
  end

  def new
    @ripple = Ripple.new
    @ponds = Pond.all.order(:name)
    # If coming from a specific pond, pre-select it
    @ripple.pond_id = params[:pond_id] if params[:pond_id]
  end

  def create
    @ripple = Ripple.new(ripple_params)
    @ripple.user = current_user
    
    if @ripple.save
      redirect_to @ripple, notice: 'Post was successfully created.'
    else
      @ponds = Pond.all.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    unless @ripple.user == current_user
      redirect_to @ripple, alert: 'Not authorized to edit this ripple.'
    end
  end

  def update
    unless @ripple.user == current_user
      redirect_to @ripple, alert: 'Not authorized to edit this ripple.'
      return
    end
    
    if @ripple.update(ripple_params)
      redirect_to @ripple, notice: 'Ripple was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    unless @ripple.user == current_user || current_user&.admin?
      redirect_to ripples_path, alert: 'Not authorized to delete this ripple.'
      return
    end
    
    pond = @ripple.pond
    
    # If admin is deleting someone else's post, create notification
    if current_user&.admin? && @ripple.user != current_user
      deletion_reason = params[:deletion_reason]
      if deletion_reason.blank?
        redirect_back(fallback_location: @ripple, alert: 'Deletion reason is required for admin deletions.')
        return
      end
      
      Notification.create_for_deleted_content(@ripple.user, 'post', deletion_reason)
    end
    
    @ripple.destroy
    redirect_to pond, notice: 'Ripple was successfully deleted.'
  end
  
  def vote
    vote = @ripple.votes.find_or_initialize_by(user: current_user)
    vote_type = params[:vote_type].to_i
    
    if vote.persisted? && vote.vote_type == vote_type
      # Remove vote if clicking the same button
      vote.destroy
      message = 'Vote removed.'
    else
      # Create or update vote
      vote.vote_type = vote_type
      vote.save
      message = vote_type == 1 ? 'Upvoted!' : 'Downvoted!'
    end
    
    redirect_back(fallback_location: @ripple, notice: message)
  end
  
  private
  
  def set_ripple
    @ripple = Ripple.find(params[:id])
  end
  
  def ripple_params
    params.require(:ripple).permit(:title, :content, :pond_id)
  end
end
