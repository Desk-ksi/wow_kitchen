class CookingRecord < ApplicationRecord
  belongs_to :user

  validates :recipe_id, presence: true
  validates :recipe_title, presence: true
  validates :score, presence: true
end
