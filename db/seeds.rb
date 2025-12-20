# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#

BATCH_SIZE = 100

file_path = Rails.root.join("db", "data", "recipes-en.json")
raise "Seed file not found: #{file_path}" unless File.exist?(file_path)

json = JSON.parse(File.read(file_path))


puts "Starting to seed recipes from #{file_path}"
start_time = Time.current

json.each_slice(BATCH_SIZE) do |batch|
  ActiveRecord::Base.transaction do
    batch.each do |r|
      recipe = Recipe.find_or_initialize_by(title: r.fetch("title"))
      recipe.update!(
        cook_time: r["cook_time"],
        prep_time: r["prep_time"],
        ratings: r["ratings"],
        cuisine: r["cuisine"],
        category: r["category"],
        author: r["author"],
        image: r["image"]
      )

      ingredients = r.fetch("ingredients", []).map do |raw_ingredient|
        {
          recipe_id: recipe.id,
          raw_ingredient: raw_ingredient,
          created_at: Time.current,
          updated_at: Time.current
        }
      end

      RecipeIngredient.insert_all(
        ingredients,
        unique_by: %i[recipe_id raw_ingredient] # Clean up (skip) duplicate ingredients
      ) if ingredients.any?
    end
    puts "Seeded batch of #{batch.size} recipes"
  end
end
end_time = Time.current

puts "Finished seeding recipes in #{end_time - start_time} seconds"
puts "Seeded #{Recipe.count} recipes"
puts "Seeded #{RecipeIngredient.count} raw ingredients"
