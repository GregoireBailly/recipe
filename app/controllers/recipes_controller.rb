class RecipesController < ApplicationController
  def index
    @recipes = Recipe.none
  end

  def search
    if params[:ingredient_ids].present?
      ingredient_ids = params[:ingredient_ids].map(&:to_i)
      @recipes = Recipe.joins(:recipe_ingredients)
                       .where(recipe_ingredients: { ingredient_id: ingredient_ids })
                       .group("recipes.id")
                       .having("COUNT(recipe_ingredients.id) = ?", ingredient_ids.size)
    else
      @recipes = Recipe.none
    end

    render :index
  end

  def show
    @recipe = Recipe.includes(:recipe_ingredients).find(params[:id])
  end
end
