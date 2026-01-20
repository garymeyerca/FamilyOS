class ChecksController < ApplicationController
  before_action :authenticate!
  before_action :set_item

  def create
    @check = @item.checks.build(
      done_on: Date.current,
      done_by: current_person
    )

    if @check.save
      redirect_back fallback_location: dashboard_path, notice: "Done!"
    else
      redirect_back fallback_location: dashboard_path, alert: "Could not mark as done."
    end
  end

  def destroy
    @check = @item.checks.find(params[:id])

    if current_person.can_manage_household?
      @check.destroy
      redirect_back fallback_location: dashboard_path, notice: "Undone."
    else
      redirect_back fallback_location: dashboard_path, alert: "You can't undo this."
    end
  end

  def verify
    @check = @item.checks.find(params[:id])

    if current_person.can_manage_household?
      @check.verify!(current_person)
      redirect_back fallback_location: dashboard_path, notice: "Verified!"
    else
      redirect_back fallback_location: dashboard_path, alert: "You can't verify this."
    end
  end

  private

  def set_item
    @item = Item.joins(:list)
                .where(lists: { household_id: current_household.id })
                .find(params[:item_id])
  end
end
