class ListsController < ApplicationController
  before_action :authenticate!
  before_action :authenticate_parent!, except: [:index, :show]
  before_action :set_list, only: [:show, :edit, :update, :destroy]

  def index
    @lists = current_household.lists.includes(:owner, :items).order(:kind, :title)
  end

  def show
    @items = @list.items.active.by_position.includes(:checks)
  end

  def new
    @list = current_household.lists.build
  end

  def create
    @list = current_household.lists.build(list_params)

    if @list.save
      redirect_to @list, notice: "List created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @list.update(list_params)
      redirect_to @list, notice: "List updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @list.destroy
    redirect_to lists_path, notice: "List deleted."
  end

  private

  def set_list
    @list = current_household.lists.find(params[:id])
  end

  def list_params
    params.require(:list).permit(:title, :kind, :owner_id, :routine_time)
  end
end
