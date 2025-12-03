# Here is a draft of the developper roadmap I'm planning to follow

1. Dataset exploration (and maybe cleaning)

2. Setting up blank rails web server.
With proper dev tools (tests, lint, maybe ci?)

3. Create and populate the DB
Think about structure, normalization, and search opti

4. Define search rules (in a way that can be changed easily)
   - Basic ingredients (flour, sugar, salt, oil ...) are assumed to be owned by everyone
   - 

5. Implement search endpoint

6.  Implement front-end 
6.1 Input form (multi select with autocompletion?)
6.2 Display results basic
6.3 Display results: nice with images


7. Play and test, to validate rules and relance of user story n°2

8. Apply feedback

9. US n°2

10. Create a recap doc: 
    - What could be improved
    - What has been ignored
    - Next steps


## User stories

- As a cook, I want to provide the application with a list of ingredients I own in order to be given the 10 most relevant recipes I can cook.

- As a user that ran a first search, if I'm not satisfied with the first recipes, I want to be able to relauch the "search" to get different recipes.