class IngredientsController < ApplicationController
  def autocomplete
    substring = params[:q].to_s.downcase

    render json: ingredients(substring)
  end

  private

  def ingredients(substring)
    fetch_ingredient_suggestions(substring).limit(10).pluck(:id, :name).map { |id, name| { id: id, name: name.titleize } }
  end

  def fetch_ingredient_suggestions(substring)
    return Ingredient.order(:name) if substring.strip.empty?

    Ingredient.where("name LIKE ?", "%#{substring.downcase}%") # name is already stored in lowercase
  end
end
