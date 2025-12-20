class Recipe < ApplicationRecord
    has_many :recipe_ingredients, dependent: :destroy

      validates :title, presence: true, uniqueness: true

    # Virtual attribute for the view to show matched ingredient count
    attr_accessor :matched_ingredient_count

    def self.top_matches(ingredient_ids, limit = 20)
        recipes = joins(:recipe_ingredients)
            .where(recipe_ingredients: { ingredient_id: ingredient_ids })
            .distinct
            .includes(:recipe_ingredients)

        recipes.sort_by do |recipe|
            matched_count = recipe.recipe_ingredients.map(&:ingredient_id).count { |id| ingredient_ids.include?(id) }
            recipe.matched_ingredient_count = matched_count
            -(matched_count + recipe.ratings.to_f * 0.01)
        end.first(limit)
    end
end
