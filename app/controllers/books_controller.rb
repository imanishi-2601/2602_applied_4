class BooksController < ApplicationController
  before_action :set_book, only: [:show, :edit, :update, :destroy]
  before_action :require_owner!, only: [:edit, :update, :destroy]

  def index
    @user     = Current.session.user          # 左カラム User info
    @new_book = Book.new                      # 左カラム New bookフォーム
    @book     = Book.new                    # 左カラム New bookフォーム（エラーメッセージ用）
    @books    = Book.includes(:user, :comments).all      # 右：Books一覧
    @comment  = Comment.new
  end

  def create
    @new_book = Book.new(book_params)         # 左カラム New bookフォーム（入力値保持）
    @new_book.user = Current.session.user

    if @new_book.save
      redirect_to book_path(@new_book), notice: "Book was successfully created."
    else
      @user  = Current.session.user
      @books = Book.includes(:user).all
      render :index, status: :unprocessable_entity
    end

  end

  def show
    # @book は set_book で取得済み（右：本の詳細）
    @user     = @book.user                    # 左カラム User info（本の投稿者）
    @new_book = Book.new                      # 左カラム New bookフォーム
    @comments = @book.comments.includes(:user).order(created_at: :desc)
  end

  def edit
    # @book は set_book で取得済み
  end

  def update
    # @book は set_book で取得済み
    if @book.update(book_params)
      redirect_to book_path(@book), notice: "Book was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # @book は set_book で取得済み
    @book.destroy
    redirect_to books_path, notice: "Book deleted!", status: :see_other
    @follow.destroy
    redirect_back to books_path, notice: "フォローを解除しました"
  end

  def search
    @q = params[:q].to_s.strip

    @books = Book.includes(:user).order(created_at: :desc)

    if @q.present?
      @books = @books.where(
        "title LIKE :q OR body LIKE :q",
        q: "%#{@q}%"
      )
    else
      @books = Book.none
    end
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

def require_owner!
  return if @book.user == Current.session.user

  redirect_to books_path, alert: "権限がありません", status: :see_other
end

  def book_params
    params.require(:book).permit(:title, :body)
  end
end