require 'rails_helper'

RSpec.describe "Caches", type: :system do
  include SpoonacularApiCacheStub
  include SessionMacros
  describe "レシピ検索後の挙動" do
    # 前回のテストのキャッシュが残って、テストに影響しないために、キャッシュを最初にクリアする
    before { Rails.cache.clear }
    before { spoonacular_api_cache_stub }
    before { llm_mood_change_cache_stub }
    before { llm_translate_cache_stub }
    before { spoonacular_api_ids_cache_stub }
    let(:user) { FactoryBot.create(:user) }
    context "レシピ出力後の出力方法の確認" do
      it "レシピが3件出力され、出力後はキャッシュからデータを取得し、1時間経過後は再度IDでレシピを検索するか" do
        login(user)
        find("#mood").set("東南アジアの激辛料理")
        click_on "検索！"
        expect(page).to have_current_path(recipes_path)
        expect(page).to have_content("こんなレシピはいかがですか？")
        expect(page).to have_content("ムール貝のタイ風蒸し")
        expect(page).to have_content("ヤム・マムアン")
        expect(page).to have_content("タイ風グリーンマンゴーサラダ")
        expect(page).to have_css(".wk-card", count: 3)
        # このテスト内でAPIにリクエストを行ったかを確認している（以下参考のURL）
        # https://shinkufencer.hateblo.jp/entry/2019/01/18/233000#:~:text=https%3A//example.com%20%E3%81%AB%201%E5%9B%9E%E3%81%A7%E3%82%82get%E3%81%97%E3%81%9F%E3%81%8B%E3%82%92%E6%9B%B8%E3%81%8D%E3%81%9F%E3%81%84%E5%A0%B4%E5%90%88%E3%81%AF%E4%B8%8B%E8%A8%98
        # https://github.com/bblimke/webmock#:~:text=RSpec%E3%81%A7%E6%9C%9F%E5%BE%85%E5%80%A4%E3%82%92%E8%A8%AD%E5%AE%9A%E3%81%99%E3%82%8Ba_request

        # テスト内で、spoonacularAPIを読んでいるか確認(once 1回だけ呼ばれたか)
        expect(a_request(:get, "https://api.spoonacular.com/recipes/complexSearch")
        .with(query: hash_including({ "query" => "barbecue" }))).to have_been_made.once
        # テスト内でllmのmood_changeをAPIで呼び出しているか確認
        expect(a_request(:post, "https://api.anthropic.com/v1/messages")
        .with(body: hash_including({ messages: [ { role: "user", content: "東南アジアの激辛料理" } ] }))).to have_been_made.once
        # テスト内でllmのtranslateをAPIで呼び出しているか確認
        expect(a_request(:post, "https://api.anthropic.com/v1/messages")
        .with(body: hash_including({ system: /料理レシピの翻訳家/ }))).to have_been_made.once
        # IDを元にspoonacularAPIを呼び出していないか確認（not_to have_been_made　全くAPIが呼ばれていないか確認）
        expect(a_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
        .with(query: hash_including({ "ids" => "663177,663113,645474" }))).not_to have_been_made

        # ここで再度recipes_pathに訪れる。キャッシュからデータを取得していればAPIの取得回数に変化がないはず
        visit recipes_path
        # この処理の前にAPIを読んでいるため、APIを呼んだ回数は1回から変わっていないはず
        expect(a_request(:get, "https://api.spoonacular.com/recipes/complexSearch")
        .with(query: hash_including({ "query" => "barbecue" }))).to have_been_made.once
        expect(a_request(:post, "https://api.anthropic.com/v1/messages")
        .with(body: hash_including({ messages: [ { role: "user", content: "東南アジアの激辛料理" } ] }))).to have_been_made.once
        expect(a_request(:post, "https://api.anthropic.com/v1/messages")
        .with(body: hash_including({ system: /料理レシピの翻訳家/ }))).to have_been_made.once
        # IDを元にspoonacularAPIを呼び出していないか確認
        expect(a_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
        .with(query: hash_including({ "ids" => "663177,663113,645474" }))).not_to have_been_made

        # 時間を1時間1分進める。このメソッドを使えるようにするには、テストの設定ファイルである、spec/rails_helper.rbに設定を書いておく必要がある
        # https://qiita.com/aisplay/items/ab76110d77367c34ae54#:~:text=%E3%82%92%E4%BD%BF%E3%81%86%E3%81%93%E3%81%A8%E3%81%AB%E3%80%82-,rails_helper.rb%E3%81%AE%E8%A8%AD%E5%AE%9A,-%23%20%E4%B8%8B%E8%A8%98%E3%81%AE%E8%A8%AD%E5%AE%9A
        # config.include ActiveSupport::Testing::TimeHelpers
        travel 1.hour + 1.minute
        visit recipes_path
        expect(page).to have_current_path(recipes_path)
        expect(page).to have_content("こんなレシピはいかがですか？")
        expect(page).to have_content("ムール貝のタイ風蒸し")
        expect(page).to have_content("ヤム・マムアン")
        expect(page).to have_content("タイ風グリーンマンゴーサラダ")
        expect(page).to have_css(".wk-card", count: 3)
        expect(a_request(:get, "https://api.spoonacular.com/recipes/complexSearch")
        .with(query: hash_including({ "query" => "barbecue" }))).to have_been_made.once
        expect(a_request(:post, "https://api.anthropic.com/v1/messages")
        .with(body: hash_including({ messages: [ { role: "user", content: "東南アジアの激辛料理" } ] }))).to have_been_made.once
        # ここは再度spoonacularAPIを呼んでいるため、翻訳も使うはず。ということはリクエスト回数が2回になっているはず
        expect(a_request(:post, "https://api.anthropic.com/v1/messages")
        .with(body: hash_including({ system: /料理レシピの翻訳家/ }))).to have_been_made.twice
        # 1時間以上経過しているため、IDを元にAPIを呼ぶか確認。ここまで呼んでいないため、計1回呼んでいるはず
        expect(a_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
        .with(query: hash_including({ "ids" => "663177,663113,645474" }))).to have_been_made.once
      end
    end
  end
end
