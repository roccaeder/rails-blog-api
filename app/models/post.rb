class Post < ApplicationRecord
  belongs_to :user

  validates :title, presence: true
  validates :content, presence: true
  validates :published, inclusion: { in: [ true, false ] }
  validates :user_id, presence: true

  def as_json(options = {})
    hash = super(options.except(:include))
    hash.except!("user_id") # Exclude user_id from the JSON output
    hash["author"] = {
      id: user.id,
      name: user.name,
      email: user.email
    }
    hash
  end
end
