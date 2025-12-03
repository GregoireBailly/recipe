require 'rails_helper'

RSpec.describe IngredientsController, type: :controller do
  describe "GET #autocomplete" do
    before do
      RecipeIngredient.delete_all
      Ingredient.delete_all
      @salt       = Ingredient.create!(name: "salt")
      @sugar      = Ingredient.create!(name: "sugar")
      @pepper     = Ingredient.create!(name: "pepper")
      @olive_oil  = Ingredient.create!(name: "olive-oil")
    end

    let(:query) { "salt" }
    subject { get :autocomplete, params: { q: query } }

    it "returns objects with id and titleized name" do
      subject
      json = JSON.parse(response.body)
      expect(json.first.keys).to contain_exactly("id", "name")
      expect(json.first["id"]).to eq(@salt.id)
      expect(json.first["name"]).to eq("Salt")
    end

    context "when query is empty" do
      let(:query) { "" }

      it "returns all ingredients alphabetically" do
        subject
        expect(response).to have_http_status(:success)
        json = JSON.parse(response.body)

        expect(json.map { |i| i["name"] }).to eq([ "Olive Oil", "Pepper", "Salt", "Sugar" ].sort)
      end
    end

    context "when query is provided" do
      let(:query) { "pe" }

      it "returns matching ingredients" do
        subject
        json = JSON.parse(response.body)
        names = json.map { |i| i["name"] }

        expect(names).to include("Pepper")
        expect(names).not_to include("Salt")
      end

      context "when query has case differences" do
        let(:query) { "PE" }

        it "is case-insensitive" do
          subject
          json = JSON.parse(response.body)
          names = json.map { |i| i["name"] }

          expect(names).to include("Pepper")
        end
      end
    end

    context "when query has too many results" do
      let(:query) { "test" }
      before do
        12.times { |i| Ingredient.create!(name: "test_ingredient_#{i}") }
      end
      it "limits results to 10 items" do
        subject
        json = JSON.parse(response.body)

        expect(json.length).to eq(10)
      end
    end
  end
end
