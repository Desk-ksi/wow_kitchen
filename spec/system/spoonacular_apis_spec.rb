require 'rails_helper'

RSpec.describe "SpoonacularApis", type: :system do
  include SpoonacularApiStub
  include SessionMacros
  describe "レシピ検索" do
    before { spoonacular_api_stub }
    before { llm_mood_change_stub }
    let(:user) { FactoryBot.create(:user) }
    context "レシピを検索したが検索条件に当てはまるレシピが出力されなかった" do
      it "当てはまるレシピがなかったら、トップページに遷移して、フラッシュメッセージを表示するか" do
        login(user)
        find("#mood").set("豪快アメリカンなバーベキュー料理")
        click_on "検索！"
        expect(page).to have_current_path(root_path)
        expect(page).to have_content("アメリカンなバーベキュー料理で検索しましたが、レシピが見つかりませんでした") 
      end
    end
  end  
end
