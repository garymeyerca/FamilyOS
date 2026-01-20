class ItemsController < ApplicationController
  before_action :authenticate!
  before_action :authenticate_parent!
  before_action :set_list
  before_action :set_item, only: [:edit, :update, :destroy]

  def new
    @item = @list.items.build
  end

  def create
    @item = @list.items.build(item_params)

    if @item.save
      redirect_to @list, notice: "Item added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @item.update(item_params)
      redirect_to @list, notice: "Item updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @item.destroy
    redirect_to @list, notice: "Item removed."
  end

  private

  def set_list
    @list = current_household.lists.find(params[:list_id])
  end

  def set_item
    @item = @list.items.find(params[:id])
  end

  def item_params
    params.require(:item).permit(
      :title, :notes, :due_on, :estimate_bucket,
      :position, :requires_verification, :status,
      schedule_rule: [:type, days: []]
    )
  end
end
