class PeopleController < ApplicationController
  before_action :authenticate!
  before_action :authenticate_parent!
  before_action :set_person, only: [:edit, :update, :destroy]

  def index
    @people = current_household.people.order(:role, :name)
  end

  def new
    @person = current_household.people.build
  end

  def create
    @person = current_household.people.build(person_params)

    if @person.save
      redirect_to people_path, notice: "#{@person.name} added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @person.update(person_params)
      redirect_to people_path, notice: "#{@person.name} updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @person == current_person
      redirect_to people_path, alert: "You can't remove yourself."
    else
      @person.update!(active: false)
      redirect_to people_path, notice: "#{@person.name} removed."
    end
  end

  private

  def set_person
    @person = current_household.people.find(params[:id])
  end

  def person_params
    permitted = [:name, :role, :avatar_color, :active]
    permitted += [:password, :password_confirmation] if params[:person][:role].to_s.in?(%w[parent caregiver])
    permitted << :pin if params[:person][:role].to_s == "child"

    params.require(:person).permit(permitted)
  end
end
