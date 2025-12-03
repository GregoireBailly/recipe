class IngredientNormalizer
  def self.normalize(s)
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

    s.gsub!(/,?\s*to taste/, "")
    s.gsub!(/,?\s*or to taste/, "")
    s.gsub!(/,?\s*or more to taste/, "")
    s.gsub!(/,?\s*for garnish/, "")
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

  # Process all recipe ingredients without linked ingredient
  def self.run!
    unnormalized_r_ingredients = RecipeIngredient.where(ingredient_id: nil)
    ri_count = unnormalized_r_ingredients.count
    ingredients_before = Ingredient.count

    unnormalized_r_ingredients.find_each do |ri|
        normalized_name = normalize(ri.raw_ingredient)

        ingredient = Ingredient.find_or_create_by!(name: normalized_name)
        ri.update!(ingredient: ingredient)
    end

    created_ingredients = Ingredient.count - ingredients_before
    puts "Recipe ingredients processed: #{ri_count}, Unique ingredients created: #{created_ingredients}"
  end
end
