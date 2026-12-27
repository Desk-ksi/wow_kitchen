require 'rails_helper'

RSpec.describe "MyPages", type: :system do
  describe "マイページのテスト" do
    include SessionMacros
    context "作った記録のないテスト" do
      let(:user) { FactoryBot.create(:user, email: "test@example.com") }
      before { login(user) }
      before { find("#header-mypage-button").click }
      it "ユーザー情報ニックネームが表示されているか" do
        expect(page).to have_content("テスト")
      end

      it "ユーザーのメールアドレスが表示されているか" do 
        expect(page).to have_content("test@example.com")
      end

      it "ユーザー情報編集ボタンは表示されているか" do
        expect(page).to have_selector(".mypage-edit-btn")
      end

      it "記録がないことを表示するか" do
        expect(page).to have_content("まだ記録がありません")
        expect(page).to have_content("作った料理を記録すると、ここに表示されます")
      end
    end

    context "作った記録のあるテスト" do
      # cooking_recordのfactorybotにassociation :userを設定しているため、factorybotのcooking_recordを作成すると、userも作られる
      # そして、そのuserでログインすると（before { login(cooking_record.user) }）、作ったcooking_recordがマイページに表示される。
      # cooking_recordが作られた時に一緒にできたuserだから、「cooking_record.user」で取り出せる
      let!(:cooking_record) { FactoryBot.create(:cooking_record) }
      before { login(cooking_record.user) }
      before { find("#header-mypage-button").click }
      it "記録したレシピ名が表示されているか" do
        expect(page).to have_content("記録したレシピ")
      end

      it "記録したレシピ評価の星が3つで表示されているか" do
        expect(page).to have_selector(".mypage-star-filled", count: 3)
        expect(page).to have_selector(".mypage-star-empty", count: 2)
      end

      it "レシピの画像が表示されているか" do
        expect(page).to have_selector("img[src='https://test.com']")
      end
    end
  end
end
