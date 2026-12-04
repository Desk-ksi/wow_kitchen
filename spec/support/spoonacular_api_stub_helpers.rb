module SpoonacularApiStub

  def spoonacular_api_atub
    # 他のシステムテストがテストできるように、全体はspec/rails_helper.rb WebMock.allow_net_connect!で許可している
    # スタブを正確に使うと、WebMockはAPIにリクエストを送らず、スタブを実行する
    # リクエストの送り先（これでどの機能を使うか決まっている）。llmと違ってfaradayで実装しているため、APIを呼び出す時のURLでOK
    WebMock.stub_request(:post, "https://api.spoonacular.com/recipes/complexSearch")
            # リクエストに対する偽のclaudeのレスポンス。レスポンスの基本形を公式で見て、必要なところをレスポンスとして指定する
            # .to_return だと、返事がJSONだとSDKに伝わらず、読み取れずにエラーになった
            .to_return(status: 302,
              body: { "results": [], "offset": 0, "number": 3, "totalResults": 0
             }.to_json
              # https://github.com/bblimke/webmock/issues/449
              # .to_jsonを付けずにテストを実行したら、ハッシュはレスポンスで返せないとエラーになった
              # .to_jsonか.to_xmlしなさいとあったため、.to_jsonでJSON形式の文字列変換する
            )
  end
end

# レシピがなかった時の出力
# {"results" => [], "offset" => 0, "number" => 3, "totalResults" => 8}