require 'rails_helper'

RSpec.describe "StaticPages", type: :system do
  include SpoonacularApiCacheStub
  describe "トップページ" do
    before { visit root_path }
    before { spoonacular_api_cache_stub }
    before { llm_mood_change_cache_stub }
    before { llm_translate_cache_stub }
    it "トップページに遷移できれば成功" do
      expect(current_path).to eq root_path
    end
    it "トップページにmood入力フォームがあれば成功" do
      expect(page).to have_css("#mood")
    end
    it "トップページにWow！な料理で日常にWow！をという文字列があれば成功" do
      expect(page).to have_content("Wow！な料理で日常にWow！を")
    end
    it "検索フォームに何も入力せず検索を実施すると、どんなものが食べたいかを入力して検索してくださいとフラッシュメッセージが表示される" do
      find("#search-button").click
      expect(page).to have_content("どんなものが食べたいかを入力して検索してください")
    end
    it "文字数を200文字以上入力しても、200文字になるか" do
      find("#mood").set("#{'a' * 201}")
      expect(find("#mood").value.length).to eq 200
    end
  end
end
