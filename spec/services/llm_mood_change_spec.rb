require 'rails_helper'

RSpec.describe LlmMoodChange do
  include LlmMoodChangeStub
  describe "LLMレスレスポンスの確認" do
    before { llm_mood_change_stub }
    let(:true_keys) { [ "query", "cuisine", "type" ] }
    context "LLMレスポンスのハッシュを確認" do
      it "レスポンスの使えないハッシュ(bad)を削除するか" do
        instance = LlmMoodChange.new()
        result = instance.mood_change("肉でアメリカ風の豪快なバーベキュー料理")
        expect(result.keys).to match_array(true_keys)
      end
    end
  end
end
