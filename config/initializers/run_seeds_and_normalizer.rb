if Rails.env.production?
  Rails.application.config.after_initialize do
    puts "Running seeds..."
    load Rails.root.join("db", "seeds.rb")

    puts "Running normalizer..."
    IngredientNormalizer.run!
  end
end
