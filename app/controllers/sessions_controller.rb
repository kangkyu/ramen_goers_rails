class SessionsController < ApplicationController
  before_action :require_logout, only: [:new, :login]

  def new
    @user = User.new
  end

  def create
    @user = User.new(sign_up_params)

    if @user.save
      sign_in @user
      redirect_to home_path, notice: "Account created successfully"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def login
    # Render login form
  end

  def authenticate
    user = User.find_by(email: params[:email])

    if user&.password_matches?(params[:password])
      sign_in user
      redirect_to home_path, notice: "Logged in successfully"
    else
      redirect_to login_path, alert: "Invalid email or password"
    end
  end

  def google
    user = User.from_google(request.env["omniauth.auth"])

    if user
      sign_in user
      redirect_to home_path, notice: "Signed in successfully"
    else
      redirect_to login_path, alert: "That email already has a password account. Please sign in with your password."
    end
  end

  def google_failure
    redirect_to login_path, alert: "Google sign-in didn't work. Please try again."
  end

  def destroy
    reset_session
    redirect_to home_path, notice: "Logged out successfully"
  end

  private

  # A fresh session on every sign-in prevents session fixation
  def sign_in(user)
    reset_session
    session[:user_id] = user.id
  end

  def sign_up_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
end
