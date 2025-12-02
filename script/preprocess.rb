require 'json'

def strip_quantity(s)
  s = s.dup.downcase
  # Remove content within parentheses (ex: "12 fluid ounces)")
  s.gsub!(/\([^)]*\)/, "")

  # Remove plain numbers
  s.gsub!(/\b\d+\b/, "")

  # Remove 12x12 patterns
  s.gsub!(/\b\d+\s*x\s*\d+\b/i, "")

  # Remove fractions (ex: "1/2", "¾")
  s.gsub!(/\b\d+\s*\/\s*\d+\b/, "")
  s.gsub!(/[¼½¾⅓⅔⅛⅜⅝⅞]/, "")


  units = %w[
    teaspoon teaspoons tablespoon tablespoons cup cups
    gram grams g kg kilogram kilograms ml liter liters pinch handful inch pint
  ]
  s.gsub!(/\b(#{units.join("|")})\b/, "")

  # Remove adjective descriptors
  descriptors = %w[
    chopped diced minced sliced grated shredded ground cored cubed julienned
    fresh dried crushed roasted baked fried steamed boiled
    lukewarm warm cold hot fresh raw organic
    large small whole crushed peeled seeded
    unsalted salted melted softened
    extra-virgin virgin
    large small medium
    divided halved quartered
    finely coarsely thickly thinly
    starched riced trimmed
    more
  ]
  s.gsub!(/\b(#{descriptors.join("|")})\b/, "")

  # ', or to taste'
  s.gsub!(/,?\s*to taste/, "")
  s.gsub!(/,?\s*or to taste/, "")
  s.gsub!(/,?\s*or more to taste/, "")
  # for garnish
  s.gsub!(/,?\s*for garnish/, "")
  # as needed
  s.gsub!(/,?\s*as needed/, "")
  s.gsub!(/,?\s*for dipping/, "")

  

  # Remove dashes and extra punctuation
  s.gsub!(/[-–—,.\/%*]/, " ")
  # Remove and, or
  s.gsub!(/\b(and|or)\b/, " ")

  # Cleanup extra spaces
  s.gsub!(/\s+/, " ")
  s.strip
end

file_path = "recipes-en.json"

# Read the file
file_contents = File.read(file_path)

# Parse the JSON
recipes = JSON.parse(file_contents)

# Inspect the dataset
puts "Loaded #{recipes.size} recipes"

# Example: print recipe names
ingredients = {}
recipes.each do |recipe|
  recipe["ingredients"].each do |ingredient|
    # display English cucumber before stripping
    # if ingredient.include?("cored tomatoes with juice")
    #   puts "Before: #{ingredient}"
    # end
    ingredients[strip_quantity(ingredient)] = true
  end
end

puts "Unique ingredients: #{ingredients.keys.size}"
puts ingredients.keys.sort[0..200]
