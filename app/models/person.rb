class Person < ApplicationRecord
  belongs_to :household
  has_many :sessions, dependent: :destroy
  has_many :owned_lists, class_name: "List", foreign_key: :owner_id, dependent: :nullify
  has_many :checks_done, class_name: "Check", foreign_key: :done_by_id, dependent: :destroy
  has_many :checks_verified, class_name: "Check", foreign_key: :verified_by_id, dependent: :nullify

  enum :role, { parent: 0, caregiver: 1, child: 2 }

  has_secure_password validations: false

  validates :name, presence: true, uniqueness: { scope: :household_id }
  validates :role, presence: true
  validates :password, presence: true, length: { minimum: 6 }, if: :requires_password?
  validate :pin_format, if: :child?

  scope :active, -> { where(active: true) }

  def initials
    name.split.map(&:first).join.upcase[0, 2]
  end

  # PIN methods for children
  def pin=(new_pin)
    return if new_pin.blank?
    self.pin_digest = BCrypt::Password.create(new_pin)
  end

  def authenticate_pin(attempt)
    return false if pin_digest.blank?
    BCrypt::Password.new(pin_digest).is_password?(attempt)
  end

  def has_pin?
    pin_digest.present?
  end

  def can_manage_household?
    parent? || caregiver?
  end

  private

  def requires_password?
    parent? || caregiver?
  end

  def pin_format
    # PIN validation happens through authenticate_pin
  end
end
