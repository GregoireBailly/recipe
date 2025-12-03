require 'rails_helper'

RSpec.describe Recipe, type: :model do
  around(:all) do |example|
    RecipeIngredient.delete_all
    Ingredient.delete_all
    Recipe.delete_all
    example.run
    RecipeIngredient.delete_all
    Ingredient.delete_all
    Recipe.delete_all
  end

  let!(:ingredient1) { Ingredient.create!(name: "Tomato") }
  let!(:ingredient2) { Ingredient.create!(name: "Basil") }
  let!(:ingredient3) { Ingredient.create!(name: "Cheese") }

  let!(:recipe1) do
    r = Recipe.create!(title: "Caprese Salad", ratings: 4.5)
    r.recipe_ingredients.create!(ingredient: ingredient1, raw_ingredient: "Tomato")
    r.recipe_ingredients.create!(ingredient: ingredient2, raw_ingredient: "Basil")
    r
  end

  let!(:recipe2) do
    r = Recipe.create!(title: "Cheese Toast", ratings: 4.0)
    r.recipe_ingredients.create!(ingredient: ingredient3, raw_ingredient: "Cheese")
    r
  end

  let!(:recipe3) do
    r = Recipe.create!(title: "Tomato Soup", ratings: 5.0)
    r.recipe_ingredients.create!(ingredient: ingredient1, raw_ingredient: "Tomato")
    r
  end

  describe ".top_matches" do
    it "returns recipes that match the given ingredients" do
      results = Recipe.top_matches([ ingredient1.id, ingredient2.id ])
      expect(results).to include(recipe1, recipe3)
      expect(results).not_to include(recipe2)
    end

    it "computes matched_ingredient_count correctly" do
      results = Recipe.top_matches([ ingredient1.id, ingredient2.id ])
      caprese = results.find { |r| r == recipe1 }
      soup = results.find { |r| r == recipe3 }

      expect(caprese.matched_ingredient_count).to eq(2)
      expect(soup.matched_ingredient_count).to eq(1)
    end

    context "when two recipes have same matched ingredient count" do
      it "sorts by ratings as secondary criteria" do
        results = Recipe.top_matches([ ingredient1.id ])
        expect(results.first).to eq(recipe3) # Tomato Soup(3) has higher rating than Caprese Salad(1)
      end
    end

    it "respects the limit parameter" do
      # create 25 recipes matching ingredient1
      25.times do |i|
        r = Recipe.create!(title: "Extra Recipe #{i}", ratings: 3.0)
        r.recipe_ingredients.create!(ingredient: ingredient1, raw_ingredient: "Tomato")
      end

      results = Recipe.top_matches([ ingredient1.id ], 20)
      expect(results.size).to eq(20)
    end

    it "returns an empty array when no ingredient_ids given" do
      results = Recipe.top_matches([], 10)
      expect(results).to eq([])
    end
  end
end
