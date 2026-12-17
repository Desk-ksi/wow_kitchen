require 'rails_helper'

RSpec.describe "ShowJapaneses", type: :system do
  describe "レシピ詳細の材料、調味料変換テスト" do
    include SessionMacros
    include SpoonacularApiCacheStub
    include LlmChangeJapanese
    before { Rails.cache.clear }
    before { llm_mood_change_cache_stub }
    before { spoonacular_api_cache_stub }
    before { llm_translate_cache_stub }
    before { llm_change_japanese }
    let(:user) { FactoryBot.create(:user) }
    it "レシピ詳細の材料、調味料が変換されているか" do
      login(user)
      fill_in "mood", with: "東南アジアの激辛料理"
      find(".btn-market-submit").click
      expect(page).to have_current_path(recipes_path)
      click_link "レシピ詳細", href: "/recipes/663177"
      expect(page).to have_current_path(recipe_path("663177"))
      click_on "日本によくある材料や調味料に変換する"
      expect(page).to have_current_path(show_japanese_recipe_path("663177"))
      expect(page).to have_content("サザエ")
      expect(page).to have_content("サザエ1キログラム")
      expect(page).to have_content("サザエを色々します")
    end

    it "レシピ変換後からレシピ詳細に戻って、元のレシピが見れるか" do
      login(user)
      fill_in "mood", with: "東南アジアの激辛料理"
      find(".btn-market-submit").click
      expect(page).to have_current_path(recipes_path)
      click_link "レシピ詳細", href: "/recipes/663177"
      expect(page).to have_current_path(recipe_path("663177"))
      click_on "日本によくある材料や調味料に変換する"
      click_on "元のレシピに戻る"
      expect(page).to have_current_path(recipe_path("663177"))
      expect(page).to have_content("ムール貝")
      expect(page).to have_content("ムール貝1キログラム")
      expect(page).to have_content("ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。")
    end

    it "レシピ変換後からレシピ詳細に戻って、さらにレシピ変換後に戻る。キャッシュから出力されているか" do
      login(user)
      fill_in "mood", with: "東南アジアの激辛料理"
      find(".btn-market-submit").click
      expect(page).to have_current_path(recipes_path)
      click_link "レシピ詳細", href: "/recipes/663177"
      expect(page).to have_current_path(recipe_path("663177"))
      # 一応翻訳は一回しか呼んでいないか確認
      expect(a_request(:post, "https://api.anthropic.com/v1/messages")
      .with(body: hash_including({ system: /料理レシピの翻訳家/ }))).to have_been_made.once
      click_on "日本によくある材料や調味料に変換する"
      # 必要はないが、これを挟まないとエラーになることがあるため、ページ読み込みの時間を確保する
      expect(page).to have_current_path(show_japanese_recipe_path("663177"))
      # 置き換えLLMにリクエストしたのが、１回か確認
      expect(a_request(:post, "https://api.anthropic.com/v1/messages")
      .with(body: hash_including({ system: /「材料と調味料を、日本のスーパーで買えるものに置き換える」担当です。/ }))).to have_been_made.once
      click_on "元のレシピに戻る"
      expect(page).to have_current_path(recipe_path("663177"))
      # ここが本番。もしもキャッシュから読み込まれていなかったら、リクエストの回数が増えて、テストが通らない
      expect(a_request(:post, "https://api.anthropic.com/v1/messages")
      .with(body: hash_including({ system: /料理レシピの翻訳家/ }))).to have_been_made.once
      click_on "日本によくある材料や調味料に変換する"
      expect(page).to have_current_path(show_japanese_recipe_path("663177"))
      # ここが本番。もしもキャッシュから読み込まれていなかったら、リクエストの回数が増えて、テストが通らない
      expect(a_request(:post, "https://api.anthropic.com/v1/messages")
      .with(body: hash_including({ system: /「材料と調味料を、日本のスーパーで買えるものに置き換える」担当です。/ }))).to have_been_made.once
    end
  end
end
