class Household < ApplicationRecord
  has_many :people, dependent: :destroy
  has_many :lists, dependent: :destroy

  validates :name, presence: true
  validates :invite_code, presence: true, uniqueness: true

  before_validation :generate_invite_code, on: :create

  scope :parents, -> { people.where(role: :parent) }
  scope :children, -> { people.where(role: :child) }

  def parents
    people.where(role: :parent)
  end

  def children
    people.where(role: :child)
  end

  def caregivers
    people.where(role: :caregiver)
  end

  private

  def generate_invite_code
    self.invite_code ||= SecureRandom.alphanumeric(8).upcase
  end
end
