class IngredientNormalizer
  BATCH_SIZE = 1000
    # Precompile big regexes for speed
    UNITS = %w[
        teaspoon teaspoons tablespoon tablespoons cup cups
        gram grams g kg kilogram kilograms ml liter liters pinch handful inch pint
    ]
    UNITS_REGEX = /\b(#{UNITS.join("|")})\b/.freeze

    DESCRIPTORS = %w[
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
    DESCRIPTORS_REGEX = /\b(#{DESCRIPTORS.join("|")})\b/.freeze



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

    # Remove units
    s.gsub!(UNITS_REGEX, "")

    # Remove adjective descriptors
    s.gsub!(DESCRIPTORS_REGEX, "")

    # Remove common phrases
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
    puts "Starting ingredient normalization..."
    start_time = Time.now

    # cache existing ingredients to minimize DB queries
    ingredient_cache = Ingredient.all.index_by(&:name)
    initial_ingredient_count = ingredient_cache.size
    updates = []

    unnormalized_r_ingredients = RecipeIngredient.where(ingredient_id: nil)
    count_to_process = unnormalized_r_ingredients.count
    puts "  Found #{count_to_process} unnormalized recipe ingredients to process."

    unnormalized_r_ingredients.find_in_batches(batch_size: BATCH_SIZE) do |batch|
      batch.each do |ri|
          normalized_name = normalize(ri.raw_ingredient)
          if normalized_name.blank?
            puts "⚠️  Empty normalized ingredient for RecipeIngredient ID=#{ri.id}: '#{ri.raw_ingredient}'"
            next
          end

          ingredient = ingredient_cache[normalized_name] || Ingredient.create!(name: normalized_name)
          ingredient_cache[normalized_name] ||= ingredient

          ri.update!(ingredient: ingredient)
      end
      puts "  Processed batch of #{batch.size} recipe ingredients."
    end

    end_time = Time.now
    puts "Ingredient normalization completed in #{end_time - start_time} seconds."
    puts "  Created #{ingredient_cache.size - initial_ingredient_count} new ingredients."
    puts "  Processed #{count_to_process} recipe ingredients."
  end
end
