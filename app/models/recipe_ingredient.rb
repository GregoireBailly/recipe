class RecipeIngredient < ApplicationRecord
  belongs_to :recipe
  belongs_to :ingredient, optional: true

  validates :raw_ingredient, presence: true
  validates :raw_ingredient, uniqueness: { scope: :recipe_id }
end
