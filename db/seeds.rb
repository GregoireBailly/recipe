# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#

require 'json'

file_path = Rails.root.join("db", "data", "recipes-en.json")
json = JSON.parse(File.read(file_path))

json.first(2000).each do |r|
  recipe = Recipe.find_or_initialize_by(title: r["title"])
  recipe.assign_attributes(
    cook_time: r["cook_time"],
    prep_time: r["prep_time"],
    ratings: r["ratings"],
    cuisine: r["cuisine"],
    category: r["category"],
    author: r["author"],
    image: r["image"]
  )
  recipe.save!

  r["ingredients"].each do |raw|
    RecipeIngredient.find_or_create_by!(
      recipe_id: recipe.id,
      raw_ingredient: raw
    )
  end
end

puts "Seeded #{Recipe.count} recipes"
puts "Seeded #{RecipeIngredient.count} raw ingredients"
