require 'rails_helper'

# view specの参考　https://relishapp.com/rspec/rspec-rails/docs/view-specs/view-spec
# どのviewsのテストかは、RSpec.describe "recipes/index"でrailsは認識している。さらにtype: :view としていることで、viewのテストと指定している
RSpec.describe "recipes/index", type: :view do
  describe "レシピ一覧画面のテスト" do
    before { @use_result = recipes }
    # render でRSpec.describe "recipes/index"のviewを実際に読み込む。このviewで必要なインスタンス変数を上で作っているため、テスト用のviewが作られる
    # コメントアウトにしているところは、最初書いてあったが、RSpec.describe "recipes/index"でいけることがわかったため使っていない。これがあっても指定できる。どっちにしろrenderは必要
    before { render } # :template => "recipes/index"
    context "レシピ一覧画面に必要なデータが出力されているか" do
      it "料理名が3件出力されているか" do
        expect(rendered).to have_content("ムール貝のタイ風蒸し")
        expect(rendered).to have_content("タイ風グリーンマンゴーサラダ")
        expect(rendered).to have_content("ヤム・マムアン")
      end

      it "料理画像がnilでもデフォルトの画像が表示されているか" do
        expect(rendered).to have_selector(".not_image_default", count: 3)
      end

      it "食文化が表示されているか" do
        expect(rendered).to have_content("タイ料理")
        expect(rendered).to have_content("アジア料理")
      end

      it "料理の種類が表示されているか" do
        expect(rendered).to have_content("メインコース")
        expect(rendered).to have_content("サラダ")
        expect(rendered).to have_content("副菜")
      end

      it "調理時間が表示されているか" do
        expect(rendered).to have_content("30分")
        expect(rendered).to have_content("20分")
        expect(rendered).to have_content("50分")
      end

      it "説明文が表示されているか" do
        expect(rendered).to have_content("ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。")
        expect(rendered).to have_content("すべての材料を乳鉢で叩き、マンゴーを加えます。")
        expect(rendered).to have_content("マンゴーとトマトをボウルに混ぜ、ドレッシングを加えます。")
      end

      it "レシピ詳細画面へのリンクボタンが表示されているか" do
        expect(rendered).to have_selector(".recipes-show-link", count: 3)
      end

      it "注意事項やクレジットが表示されているか" do
        expect(rendered).to have_content("カロリーや費用などの数値は目安で不正確な場合があります")
        expect(rendered).to have_content("アレルギーのある方は必ず材料をご確認ください")
        expect(rendered).to have_content("レシピの日本語はAIによる翻訳のため、不自然な表現や誤りが含まれることがあります")
        expect(rendered).to have_content("レシピデータの提供元")
        expect(rendered).to have_selector("#spoonacular_link")
      end
    end
  end

  private

  def recipes
    [
      {
        "id" => 663177, "image" => nil, "readyInMinutes" => 30, "servings" => 3, "preparationMinutes" => 10, "cookingMinutes" => 20,
        "aggregateLikes" => 56, "spoonacularScore" => 54.4, "creditsText" => "", "license" => "", "sourceName" => "", "sourceUrl" => "",
        "title" => "ムール貝のタイ風蒸し",
        "extendedIngredients" => [ { "image" => "", "name" => "ムール貝", "original" => "ムール貝1キログラム" } ],
        "summary" => "ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。",
        "cuisines" => [ "タイ料理", "アジア料理" ], "dishTypes" => [ "メインコース" ],
        "analyzedInstructions" => [
          { "name" => "第一工程", "steps" => [ { "number" => 1, "step" => "色々します", "ingredients" => [ { "name" => "これを使います", "image" => "" } ] } ] }
        ]
      },
      {
        "id" => 663113, "image" => "", "readyInMinutes" => 20, "servings" => 3, "preparationMinutes" => 10, "cookingMinutes" => 20,
        "aggregateLikes" => 56, "spoonacularScore" => 54.4, "creditsText" => "", "license" => "", "sourceName" => "", "sourceUrl" => "",
        "title" => "タイ風グリーンマンゴーサラダ",
        "extendedIngredients" => [ { "image" => "", "name" => "青マンゴー", "original" => "青マンゴー3カップ" } ],
        "summary" => "すべての材料を乳鉢で叩き、マンゴーを加えます。",
        "cuisines" => [ "タイ料理", "アジア料理" ], "dishTypes" => [ "サラダ" ],
        "analyzedInstructions" => [
          { "name" => "第一工程", "steps" => [ { "number" => 1, "step" => "色々します", "ingredients" => [ { "name" => "これを使います", "image" => "" } ] } ] }
        ]
      },
      {
        "id" => 645474, "image" => "", "readyInMinutes" => 50, "servings" => 3, "preparationMinutes" => 10, "cookingMinutes" => 20,
        "aggregateLikes" => 56, "spoonacularScore" => 54.4, "creditsText" => "", "license" => "", "sourceName" => "", "sourceUrl" => "",
        "title" => "ヤム・マムアン",
        "extendedIngredients" => [ { "image" => "", "name" => "唐辛子", "original" => "唐辛子2本" } ],
        "summary" => "マンゴーとトマトをボウルに混ぜ、ドレッシングを加えます。",
        "cuisines" => [ "タイ料理", "アジア料理" ], "dishTypes" => [ "副菜" ],
        "analyzedInstructions" => [
          { "name" => "第一工程", "steps" => [ { "number" => 1, "step" => "色々します", "ingredients" => [ { "name" => "これを使います", "image" => "" } ] } ] }
        ]
      }
    ]
  end
end
