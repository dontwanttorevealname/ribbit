class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_comment, only: [:vote, :edit, :update, :destroy]
  before_action :set_ripple, only: [:create]
  
  def create
    @comment = @ripple.comments.build(comment_params)
    @comment.user = current_user
    
    if @comment.save
      redirect_to @ripple, notice: 'Comment posted successfully.'
    else
      redirect_to @ripple, alert: 'Error posting comment: ' + @comment.errors.full_messages.join(', ')
    end
  end
  
  def edit
    unless @comment.user == current_user
      redirect_to ripple_path(@comment.ripple), alert: 'Not authorized to edit this comment.'
    end
  end
  
  def update
    unless @comment.user == current_user
      redirect_to ripple_path(@comment.ripple), alert: 'Not authorized to edit this comment.'
      return
    end
    
    if @comment.update(comment_params)
      redirect_to ripple_path(@comment.ripple), notice: 'Comment updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    ripple = @comment.ripple
    
    unless @comment.user == current_user || current_user&.admin?
      redirect_to ripple_path(ripple), alert: 'Not authorized to delete this comment.'
      return
    end
    
    # If admin is deleting someone else's comment, create notification
    if current_user&.admin? && @comment.user != current_user
      deletion_reason = params[:deletion_reason]
      if deletion_reason.blank?
        redirect_back(fallback_location: ripple_path(ripple), alert: 'Deletion reason is required for admin deletions.')
        return
      end
      
      Notification.create_for_deleted_content(@comment.user, 'comment', deletion_reason)
    end
    
    # Soft delete to preserve thread structure
    @comment.update(content: '[deleted]', is_deleted: true)
    redirect_to ripple_path(ripple), notice: 'Comment deleted.'
  end
  
  def vote
    ripple = @comment.ripple
    vote = @comment.votes.find_or_initialize_by(user: current_user)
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
    
    # Reload to get updated counts
    @comment.reload
    
    respond_to do |format|
      format.html { redirect_back(fallback_location: ripple_path(ripple), notice: message) }
      format.json { 
        render json: { 
          success: true,
          message: message,
          score: @comment.score,
          upvote_count: @comment.upvote_count,
          downvote_count: @comment.downvote_count,
          user_vote: vote.persisted? ? vote.vote_type : nil
        }
      }
    end
  end
  
  private
  
  def set_comment
    @comment = Comment.find(params[:id])
  end
  
  def set_ripple
    @ripple = Ripple.find(params[:ripple_id])
  end
  
  def comment_params
    params.require(:comment).permit(:content, :parent_id)
  end
end