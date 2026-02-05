class SearchController < ApplicationController
  def index
    @q     = params[:q].to_s.strip
    @match = params[:match].presence || "partial" # exact/prefix/suffix/partial
    @scope = params[:scope].presence || "books"   # books/users

    if @q.blank?
      @books = Book.none
      @users = User.none
      return
    end

    pattern = build_pattern(@q, @match)

    case @scope
    when "books"
      @books = Book.includes(:user).order(created_at: :desc).where(
        "title LIKE :p OR body LIKE :p",
        p: pattern
      )
      @users = User.none
    when "users"
      @users = User.order(created_at: :desc).where(
        "name LIKE :p OR introduction LIKE :p",
        p: pattern
      )
      @books = Book.none
    else
      @books = Book.none
      @users = User.none
    end
  end

  private

  def build_pattern(raw, match)
    # % や _ を入力されても暴れないようにエスケープ
    q = ActiveRecord::Base.sanitize_sql_like(raw)

    case match
    when "exact"  then q
    when "prefix" then "#{q}%"
    when "suffix" then "%#{q}"
    else               "%#{q}%"  # partial
    end
  end
end