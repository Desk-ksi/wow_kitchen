require 'rails_helper'

RSpec.describe CookingRecord, type: :model do
  describe "cooking_recordモデルのテスト" do
    context "全てのデータが揃っていたら登録が正常に成功する" do
      it "全ての入力が正常で登録が成功する" do
        cooking_record = FactoryBot.build(:cooking_record)
        expect(cooking_record).to be_valid
      end

      it "recipe_idがなかったらバリデーションエラーが発生する" do
        cooking_record = FactoryBot.build(:cooking_record, recipe_id: nil)
        cooking_record.valid?
        expect(cooking_record.errors).to be_of_kind(:recipe_id, :blank)
      end

      it "recipe_titleがなかったらバリデーションエラーが発生する" do
        cooking_record = FactoryBot.build(:cooking_record, recipe_title: nil)
        cooking_record.valid?
        expect(cooking_record.errors).to be_of_kind(:recipe_title, :blank)
      end

      it "scoreがなかったらバリデーションエラーが発生する" do
        cooking_record = FactoryBot.build(:cooking_record, score: nil)
        cooking_record.valid?
        expect(cooking_record.errors).to be_of_kind(:score, :blank)
      end

      it "recipe_imageがなくてもバリデーションエラーが発生しないか" do
        cooking_record = FactoryBot.build(:cooking_record, recipe_image: nil)
        expect(cooking_record).to be_valid
      end
    end
  end
end
