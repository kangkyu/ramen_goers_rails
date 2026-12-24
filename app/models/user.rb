class User < ApplicationRecord
  # The built-in validations always require a password, which Google users lack
  has_secure_password validations: false

  has_many :visits, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  validates :google_uid, uniqueness: true, allow_nil: true
  validates :password, presence: true, if: -> { new_record? && google_uid.blank? }
  validates :password, length: { minimum: 6, maximum: 72 }, confirmation: true, allow_blank: true

  # Returns nil if Google gives no verified email, or if a password account
  # already uses it. Sign-up does not verify emails, so linking the two could
  # hand the Google user an account that someone else controls.
  def self.from_google(auth)
    email = auth.info.email
    user = find_by(google_uid: auth.uid)
    return if user.nil? && (email.blank? || exists?([ "LOWER(email) = LOWER(?)", email ]))

    user ||= new(google_uid: auth.uid, email: email)
    user.update!(name: auth.info.name.presence || user.name || email, avatar_url: auth.info.image)
    user
  end

  # Used at login: a Google user has no password to check
  def password_matches?(password)
    password_digest.present? && authenticate(password).present?
  end
end
