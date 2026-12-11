require 'rails_helper'

RSpec.describe "ShowCaches", type: :system do
  include SpoonacularApiCacheStub
  include SessionMacros
  describe "レシピ詳細のテスト" do
    # 前回のテストのキャッシュが残って、テストに影響しないために、キャッシュを最初にクリアする
    before { Rails.cache.clear }
    before { spoonacular_api_cache_stub }
    before { llm_mood_change_cache_stub }
    before { llm_translate_cache_stub }
    before { spoonacular_api_ids_cache_stub }
    before { spoonacular_api_id_cache_stub }
    before { spoonacular_api_id_false_stub }
    let(:user) { FactoryBot.create(:user) }
    context "詳細のページの表示、キャッシュ、IDから情報取得のテスト" do
      it "1時間経過後にspoonacularAPIをidをkeyに呼び出してデータを取得できるか" do
        login(user)
        find("#mood").set("東南アジアの激辛料理")
        click_on "検索！"
        expect(page).to have_current_path(recipes_path)
        expect(page).to have_content("こんなレシピはいかがですか？")
        expect(page).to have_css(".wk-card", count: 3)
        visit recipe_path("663177")
        expect(page).to have_current_path(recipe_path("663177"))
        expect(page).to have_content("ムール貝のタイ風蒸し")
        expect(page).to have_content("ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。")
        # キャッシュから情報を取得できているか確認
        visit recipe_path("663177")
        expect(page).to have_current_path(recipe_path("663177"))
        expect(page).to have_content("ムール貝のタイ風蒸し")
        expect(page).to have_content("ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。")
        expect(a_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
        .with(query: hash_including({ "ids" => "663177" }))).not_to have_been_made
        # 1時間以上経過後に、SpoonacularAPIを読んで情報を取得できているか確認
        travel 1.hour + 1.minute
        visit recipe_path("663177")
        expect(page).to have_current_path(recipe_path("663177"))
        expect(page).to have_content("ムール貝のタイ風蒸し")
        expect(page).to have_content("ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。")
        expect(a_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
        .with(query: hash_including({ "ids" => "663177" }))).to have_been_made.once      
      end

      it "レシピ詳細のURLにAPIにないIDを直接入力したら一覧画面が表示されるか" do
        login(user)
        find("#mood").set("東南アジアの激辛料理")
        click_on "検索！"
        expect(page).to have_current_path(recipes_path)
        expect(page).to have_content("こんなレシピはいかがですか？")
        expect(page).to have_css(".wk-card", count: 3)
        visit recipe_path("663177")
        expect(page).to have_current_path(recipe_path("663177"))
        expect(page).to have_content("ムール貝のタイ風蒸し")
        expect(page).to have_content("ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。")
        visit recipe_path("9932419234175123487")
        expect(page).to have_current_path(recipes_path)
        expect(page).to have_content("こんなレシピはいかがですか？")
        expect(page).to have_content("レシピが見つかりませんでした。一覧から選び直してください")
        expect(page).to have_css(".wk-card", count: 3)
        # APIを読んだけど、見つからなかったから一覧に遷移したことを確認するためにAPIを1回読んだか確認
        expect(a_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
        .with(query: hash_including({ "ids" => "9932419234175123487" }))).to have_been_made.once    
      end
    end
  end
end
