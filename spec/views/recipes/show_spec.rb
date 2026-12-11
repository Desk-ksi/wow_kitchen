require 'rails_helper'

# view specの参考　https://relishapp.com/rspec/rspec-rails/docs/view-specs/view-spec
# どのviewsのテストかは、RSpec.describe "recipes/show"でrailsは認識している。さらにtype: :view としていることで、viewのテストと指定している
RSpec.describe "recipes/show", type: :view do
  describe "レシピ詳細画面のテスト" do
    before { @use_result = recipe }
    before { render }
    context "レシピ詳細画面に必要な情報が表示されているか" do
      it "画像がnilでもデフォルト画像が表示されていれば成功" do
        expect(rendered).to have_selector(".not_image_default")
      end

      it "食文化が表示されていれば成功" do
        expect(rendered).to have_content("タイ料理")
        expect(rendered).to have_content("アジア料理")
      end

      it "料理の種類が表示されていれば成功" do
        expect(rendered).to have_content("メインコース")
      end

      it "料理所要時間が表示されていれば成功" do
        expect(rendered).to have_content("30分")
      end

      it "料理名が表示されていれば成功" do
        expect(rendered).to have_content("ムール貝のタイ風蒸し")
      end

      it "料理の概要が表示されていれば成功" do
        expect(rendered).to have_content("ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。")
      end

      it "料理に対するいいねの数が表示されていれば成功" do
        expect(rendered).to have_content("56")
      end

      it "Spoonacular内の料理の評価が表示されていれば成功" do
        # スコアは.roundしているため、54.4が54になっている
        expect(rendered).to have_content("54")
      end

      it "材料名と材料の分量が表示されていれば成功" do
        expect(rendered).to have_content("ムール貝1キログラム")
      end

      it "材料を日本によくあるものに置き換えるボタンが表示されていれば成功" do
        expect(rendered).to have_selector(".show-convert-btn")
      end

      it "調理工程の説明が表示されていれば成功" do
        expect(rendered).to have_content("色々します")
      end

      it "調理工程の手順No.が表示されていれば成功" do
        expect(rendered).to have_content("手順1")
      end

      it "調理工程で使う材料の名前が表示されれば成功" do
        expect(rendered).to have_content("これを使います")
      end
    end

    context "spoonacularのクレジットが表示されていれば成功" do
      it "レシピ出典元へのリンクが表示されているか" do
        expect(rendered).to have_selector("#source-link-Url")
      end

      it "レシピ出典元の名前が表示されていれば成功" do
        expect(rendered).to have_content("出典元")
      end

      it "レシピ出典元のライセンスが表示されていれば成功" do
        expect(rendered).to have_content("C30")
      end

      it "Spoonacularへのリンクが表示されていれば成功" do
        expect(rendered).to have_selector("#spoonacular-api-link-Url")
      end

      it "注意書きが表示されていれば成功" do
        expect(rendered).to have_content("※翻訳はAIによるものです。アレルギーや栄養成分は、各自でご確認ください。")
      end
    end
  end

  private

  def recipe
      {
        "id" => 663177, "image" => nil, "readyInMinutes" => 30, "servings" => 3, "preparationMinutes" => 10, "cookingMinutes" => 20,
        "aggregateLikes" => 56, "spoonacularScore" => 54.4, "creditsText" => "spoonacular", "license" => "C30", "sourceName" => "出典元", "sourceUrl" => "https://example.com",
        "title" => "ムール貝のタイ風蒸し",
        "extendedIngredients" => [ { "image" => "", "name" => "ムール貝", "original" => "ムール貝1キログラム" } ],
        "summary" => "ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。",
        "cuisines" => [ "タイ料理", "アジア料理" ], "dishTypes" => [ "メインコース" ],
        "analyzedInstructions" => [
          { "name" => "第一工程", "steps" => [ { "number" => 1, "step" => "色々します", "ingredients" => [ { "name" => "これを使います", "image" => "" } ] } ] }
        ]
      }
  end
end
