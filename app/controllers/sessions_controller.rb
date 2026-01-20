class SessionsController < ApplicationController
  # Adult login
  def new
    redirect_to dashboard_path if signed_in?
  end

  def create
    person = Person.joins(:household).find_by(
      "LOWER(people.name) = LOWER(?)",
      params[:name]
    )

    if person&.authenticate(params[:password])
      sign_in(person)
      redirect_to dashboard_path, notice: "Welcome back, #{person.name}!"
    else
      flash.now[:alert] = "Invalid name or password."
      render :new, status: :unprocessable_entity
    end
  end

  # Child login - family selection
  def family
    @household = Household.find_by!(invite_code: params[:code].upcase)
    @children = @household.children.active.order(:name)
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Family not found. Please check your code."
  end

  # Child login - PIN entry
  def pin
    @household = Household.find_by!(invite_code: params[:code].upcase)
    @child = @household.children.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Not found."
  end

  # Child login - PIN authentication
  def pin_authenticate
    @household = Household.find_by!(invite_code: params[:code].upcase)
    @child = @household.children.find(params[:id])

    if @child.authenticate_pin(params[:pin])
      sign_in(@child)
      redirect_to dashboard_path, notice: "Hi, #{@child.name}!"
    else
      flash.now[:alert] = "Wrong PIN. Try again!"
      render :pin, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Not found."
  end

  def destroy
    sign_out
    redirect_to root_path, notice: "You've been signed out."
  end
end
