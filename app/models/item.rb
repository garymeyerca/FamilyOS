class Item < ApplicationRecord
  belongs_to :list
  has_many :checks, dependent: :destroy

  enum :status, { active: 0, archived: 1 }
  enum :estimate_bucket, { quick: 0, medium: 1, long: 2 }, prefix: true

  validates :title, presence: true

  scope :active, -> { where(status: :active) }
  scope :by_position, -> { order(:position) }

  delegate :household, to: :list
  delegate :kind, to: :list, prefix: true

  def due_today?(date = Date.current)
    case list.kind
    when "homework" then due_on.present? && due_on <= date
    when "chore" then scheduled_for?(date)
    when "routine" then true
    else false
    end
  end

  def scheduled_for?(date)
    return true if schedule_rule.blank?
    rule = schedule_rule.with_indifferent_access
    case rule[:type]
    when "daily" then true
    when "weekly" then Array(rule[:days]).include?(date.wday)
    else true
    end
  end

  def done_on?(date = Date.current)
    checks.exists?(done_on: date)
  end

  def check_for(date = Date.current)
    checks.find_by(done_on: date)
  end

  def needs_verification?(date = Date.current)
    return false unless requires_verification?
    check = check_for(date)
    check.present? && check.verified_by_id.nil?
  end
end
