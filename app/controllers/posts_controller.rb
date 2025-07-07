class PostsController < ApplicationController
  before_action :authenticate_user!, only: [ :create, :update ]
  # GET /posts
  def index
    @posts = Post.where(published: true)
    if params[:search].present? && !params[:search].nil?
      @posts = PostSearchService.search(@posts, params[:search])
    end
    render json: @posts.includes(:user), status: :ok
  end

  # GET /posts/:id
  def show
    @post = Post.find_by(id: params[:id])
    if @post.published? || (current_user && @post.user_id == current_user.id)
      render json: @post, status: :ok
    else
      render json: { error: "Post not found" }, status: :not_found
    end
  end

  # POST /posts
  def create
    @post = current_user.posts.build(create_params)
    if @post.save
      render json: @post, status: :created
    else
      render json: { error: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PUT /posts/:id
  def update
    @post = current_user.posts.find_by(id: params[:id])
    return render json: { error: "Post not found" }, status: :not_found unless @post

    if @post.update(update_params)
      render json: @post, status: :ok
    else
      render json: { error: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private
    def create_params
      params.require(:post).permit(:title, :content, :published)
    end

    def update_params
      params.require(:post).permit(:title, :content, :published)
    end
end
