class AddUniquenessIndexes < ActiveRecord::Migration[8.0]
  def change
      remove_index :ingredients, :name if index_exists?(:ingredients, :name)
      add_index :recipes, :title, unique: true

      add_index :ingredients, :name, unique: true
      add_index :recipe_ingredients,
              [ :recipe_id, :raw_ingredient ],
              unique: true,
              name: "index_recipe_ingredients_on_recipe_and_raw"
  end
end
