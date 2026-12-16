require 'rails_helper'

RSpec.describe "recipes/show_japanese", type: :view do
  describe "レシピ変換後のviewテスト" do
    before { @use_result = recipe_japanese }
    before { render }
    context "レシピ変換後の画面に変換後の要素が表示されるか" do
      it "置き換え後の食材名が表示されているか" do
        expect(rendered).to have_content("サザエ")
      end

      it "置き換え後の食材分量が表示されているか" do
        expect(rendered).to have_content("サザエ1キログラム")
      end

      it "置き換え後の料理工程で使用する材料が表示されているか" do
        expect(rendered).to have_content("サザエを使います")
      end

      it "元のレシピの戻るボタンが表示され適切なリンクが指定されているか" do
        expect(rendered).to have_content("元のレシピに戻る")
        # 元のレシピに戻るリンクになっているかを確認
        expect(rendered).to have_link "元のレシピに戻る", href: "/recipes/663177"
      end
    end
  end

  private

  def recipe_japanese
    {
      "id" => "663177", "image" => nil, "readyInMinutes" => 30, "servings" => 3, "preparationMinutes" => 10, "cookingMinutes" => 20,
      "aggregateLikes" => 56, "spoonacularScore" => 54.4, "creditsText" => "spoonacular", "license" => "C30", "sourceName" => "出典元", "sourceUrl" => "https://example.com",
      "title" => "ムール貝のタイ風蒸し",
      "extendedIngredients" => [ { "image" => "", "name" => "サザエ", "original" => "サザエ1キログラム" } ],
      "summary" => "ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。",
      "cuisines" => [ "タイ料理", "アジア料理" ], "dishTypes" => [ "メインコース" ],
      "analyzedInstructions" => [
        { "name" => "第一工程", "steps" => [ { "number" => 1, "step" => "色々します", "ingredients" => [ { "name" => "サザエを使います", "image" => "" } ] } ] }
      ]
    }
  end
end
