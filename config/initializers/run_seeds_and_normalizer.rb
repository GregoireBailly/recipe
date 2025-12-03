if Rails.env.production? && defined?(Rails::Server) # only run when starting the server, not on asset precompilation
  Rails.application.config.after_initialize do
    puts "Running pending migrations..."
    ActiveRecord::Base.connection.migration_context.migrate

    puts "Running seeds..."
    load Rails.root.join("db", "seeds.rb")

    puts "Running normalizer..."
    IngredientNormalizer.run!
  end
end
