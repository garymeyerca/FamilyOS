class List < ApplicationRecord
  belongs_to :household
  belongs_to :owner, class_name: "Person", optional: true
  has_many :items, dependent: :destroy

  enum :kind, { homework: 0, chore: 1, routine: 2 }

  validates :title, presence: true
  validates :kind, presence: true

  scope :for_person, ->(person) { where(owner: [nil, person]) }
  scope :routines, -> { where(kind: :routine) }
  scope :chores, -> { where(kind: :chore) }
  scope :homework, -> { where(kind: :homework) }

  def owned_by?(person)
    owner_id.nil? || owner_id == person.id
  end
end
