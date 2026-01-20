class RegistrationsController < ApplicationController
  def new
    redirect_to dashboard_path if signed_in?
    @household = Household.new
    @person = Person.new
  end

  def create
    @household = Household.new(household_params)
    @person = @household.people.build(person_params.merge(role: :parent))

    if @household.save
      sign_in(@person)
      redirect_to dashboard_path, notice: "Welcome to FamilyOS!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def household_params
    params.require(:household).permit(:name)
  end

  def person_params
    params.require(:person).permit(:name, :password, :password_confirmation)
  end
end
