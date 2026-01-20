class DashboardsController < ApplicationController
  before_action :authenticate!

  def show
    @today = Date.current

    if current_person.child?
      render_child_dashboard
    else
      render_parent_dashboard
    end
  end

  private

  def render_child_dashboard
    @lists = current_household.lists.for_person(current_person).includes(:items)
    @items_today = items_due_today
    @completed_today = @items_today.select { |item| item.done_on?(@today) }
    @pending_today = @items_today.reject { |item| item.done_on?(@today) }

    render :child_dashboard
  end

  def render_parent_dashboard
    @lists = current_household.lists.includes(:owner, items: :checks)
    @children = current_household.children.active.order(:name)
    @items_today = items_due_today
    @pending_verification = Check.pending_verification
                                 .joins(item: :list)
                                 .where(lists: { household_id: current_household.id })
                                 .where(done_on: @today)
                                 .includes(item: :list, done_by: [])

    render :parent_dashboard
  end

  def items_due_today
    Item.active
        .joins(:list)
        .where(lists: { household_id: current_household.id })
        .includes(:list, :checks)
        .select { |item| item.due_today?(@today) }
  end
end
