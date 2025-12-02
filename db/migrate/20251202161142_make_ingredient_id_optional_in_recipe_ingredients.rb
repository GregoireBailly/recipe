class MakeIngredientIdOptionalInRecipeIngredients < ActiveRecord::Migration[8.0]
  def change
    change_column_null :recipe_ingredients, :ingredient_id, true
  end
end
