namespace :ingredients do
  desc "Link RecipeIngredients to Ingredients by normalizing raw_ingredient names"
  task normalize: :environment do
    IngredientNormalizer.run!
  end
end
