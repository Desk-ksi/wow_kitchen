module SpoonacularApiStub
  def spoonacular_api_stub
    # 他のシステムテストがテストできるように、全体はspec/rails_helper.rb WebMock.allow_net_connect!で許可している
    # スタブを正確に使うと、WebMockはAPIにリクエストを送らず、スタブを実行する
    # リクエストの送り先（これでどの機能を使うか決まっている）。llmと違ってfaradayで実装しているため、APIを呼び出す時のURLでOKと思ったが
    # SpoonacularAPIのgetリクエストの形は「https://api.spoonacular.com/recipes/complexSearch?query=pasta&maxFat=25&number=2」こういう形
    # https://spoonacular.com/food-api/docs#Search-Recipes-Complex:~:text=Request%20and%20Response-,GET,api.spoonacular.com/recipes/complexSearch%3Fquery%3Dpasta%26maxFat%3D25%26number%3D2,-%7B%0A%20%20%20%20%22offset%22
    # API呼び出しのときには、paramsで何で検索するかを渡しているから、faradayが勝手にURLにつけてくれている。つまりWebMockもそういう形にしないといけない

    # https://github.com/bblimke/webmock#:~:text=Matching%20partial%20query%20params%20using%20hash
    # getリクエストにqueryを追加して、追加するqueryは部分一致してたらリクエストがいくようになっている（hash_including）
    WebMock.stub_request(:get, "https://api.spoonacular.com/recipes/complexSearch").with(query: hash_including({ "query" => "barbecue" }))
            # リクエストに対する偽のSpoonacularのレスポンス。レスポンスの基本形を公式で見て、必要なところをレスポンスとして指定する
            # レシピがなかった時の出力  {"results" => [], "offset" => 0, "number" => 3, "totalResults" => 0}
            .to_return(status: 200,
              body: { "results": [], "offset": 0, "number": 3, "totalResults": 0
             }.to_json
              # https://github.com/bblimke/webmock/issues/449
              # .to_jsonを付けずにテストを実行したら、ハッシュはレスポンスで返せないとエラーになった
              # .to_jsonか.to_xmlしなさいとあったため、.to_jsonでJSON形式の文字列変換する
            )
  end

  def llm_mood_change_stub
  # SpoonacularApiのテストをするための検索条件をllmが返すスタブを作成
  WebMock.stub_request(:post, "https://api.anthropic.com/v1/messages")
          .to_return_json(status: 200,
            body: { "content": [
              "text": "{ \"query\": \"barbecue\", \"cuisine\": \"American\", \"type\": \"main course\", \"summary_ja\": \"アメリカンなバーベキュー料理\" }",
              "type": "text"
            ] }.to_json
          )
  end
end
