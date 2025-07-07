class User < ApplicationRecord
  has_many :posts

  validates :email, presence: true
  validates :name, presence: true
  validates :auth_token, presence: true

  after_initialize :set_auth_token

  def set_auth_token
    unless self.auth_token.present?
      self.auth_token = SecureRandom.hex
    end
  end
end
