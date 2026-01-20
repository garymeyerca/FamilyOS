class Check < ApplicationRecord
  belongs_to :item
  belongs_to :done_by, class_name: "Person"
  belongs_to :verified_by, class_name: "Person", optional: true

  validates :done_on, presence: true, uniqueness: { scope: :item_id }
  validates :done_at, presence: true

  before_validation :set_done_at, on: :create

  scope :pending_verification, -> { where(verified_by_id: nil).joins(:item).where(items: { requires_verification: true }) }
  scope :verified, -> { where.not(verified_by_id: nil) }
  scope :for_date, ->(date) { where(done_on: date) }

  delegate :household, to: :item

  def verified?
    verified_by_id.present?
  end

  def verify!(person)
    update!(verified_by: person)
  end

  private

  def set_done_at
    self.done_at ||= Time.current
  end
end
