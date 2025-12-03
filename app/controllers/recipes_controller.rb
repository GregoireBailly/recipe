class RecipesController < ApplicationController
  def index
    @recipes = Recipe.none
  end

  def search
    if params[:ingredient_ids].present?
      ingredient_ids = params[:ingredient_ids].map(&:to_i)
      @recipes = Recipe.top_matches(ingredient_ids)
    else
      @recipes = Recipe.none
    end

    render :index
  end

  def show
    @recipe = Recipe.includes(:recipe_ingredients).find(params[:id])
  end
end
