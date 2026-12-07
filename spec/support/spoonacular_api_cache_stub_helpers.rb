module SpoonacularApiCacheStub

  def spoonacular_api_cache_stub
    # getリクエストにqueryを追加して、追加するqueryは部分一致してたらリクエストがいくようになっている（hash_including）
    WebMock.stub_request(:get, "https://api.spoonacular.com/recipes/complexSearch")
            .with(query: hash_including({ "query" => "barbecue" }))
            # リクエストに対する偽のSpoonacularのレスポンス。レスポンスの基本形を公式で見て、必要なところをレスポンスとして指定する
            # レシピがなかった時の出力  {"results" => [], "offset" => 0, "number" => 3, "totalResults" => 0}
            .to_return(status: 200,
              body: { "results": [{"id": 663177, "title": "Thai-Style Mussels"}, {"id": 663113, "title": "Thai Green Mango Salad"}, {"id": 645474, "title": "Green Mango Salad - Thai Side Dish"}], "offset": 0, "number": 3, "totalResults": 13
             }.to_json
              # https://github.com/bblimke/webmock/issues/449
              # .to_jsonを付けずにテストを実行したら、ハッシュはレスポンスで返せないとエラーになった
              # .to_jsonか.to_xmlしなさいとあったため、.to_jsonでJSON形式の文字列変換する
            )
  end

  def llm_mood_change_cache_stub
  # SpoonacularApiのテストをするための検索条件をllmが返すスタブを作成
    WebMock.stub_request(:post, "https://api.anthropic.com/v1/messages")
            # スタブはメソッド名ではなく、どんなリクエストをするかで、どのメソッドが動くか判断しているため、mood_changeとtranslateのリクエストの区別がつかなくなる
            # だからそれぞれ固有のリクエストの中身を示すことで、このリクエストはこのメソッドと示している。hash_includiingを使うことで、リクエストのbody内に以下の情報が含まれていればOK
            # mood_changeはユーザーから送られてくる、情報がテストでは決まっているため、それで特定できる
            .with(body: hash_including({ messages: [ { role: "user", content: "東南アジアの激辛料理" } ]}))
            .to_return_json(status: 200,
              body: { "content": [
                "text": "{ \"query\": \"barbecue\", \"cuisine\": \"Thai\", \"type\": \"main course\", \"summary_ja\": \"タイ料理\" }",
                "type": "text"
              ] }.to_json
            )
  end

  def llm_translate_cache_stub
    # SpoonacularApiの出力を翻訳して返すスタブを作成
    WebMock.stub_request(:post, "https://api.anthropic.com/v1/messages")
            # このリクエストの固有の情報は、リクエストのbodyのsystem:（プロンプト）内にここにしかないプロンプトが含まれている。正規表現で示している
            # 正規表現にしているのは、本当のsystemはプロンプト全文になる。その「system:プロンプト全文」がbodyに含まれていればいいが、プロンプトの中の一部に含まれているというのは正規表現が必要になる
            .with(body: hash_including({ system: /料理レシピの翻訳家/ }))
            .to_return_json(status: 200,
            body: { "content": [
              "text": "[{ \"id\": \"663177\", \"title\": \"ムール貝のタイ風蒸し\"},{ \"id\": \"663113\", \"title\": \"タイ風グリーンマンゴーサラダ\"},{ \"id\": \"645474\", \"title\": \"ヤム・マムアン\"}]",
              "type": "text"
            ] }.to_json
            )
  end

  def spoonacular_api_id_cache_stub
    # getリクエストにqueryを追加して、追加するqueryは部分一致してたらリクエストがいくようになっている（hash_including）
    WebMock.stub_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
            .with(query: hash_including({ "ids" => "663177,663113,645474" }))
            # リクエストに対する偽のSpoonacularのレスポンス。レスポンスの基本形を公式で見て、必要なところをレスポンスとして指定する
            # レシピがなかった時の出力  {"results" => [], "offset" => 0, "number" => 3, "totalResults" => 0}
            .to_return(status: 200,
              body: { "results": [{"id": 663177, "title": "Thai-Style Mussels"}, {"id": 663113, "title": "Thai Green Mango Salad"}, {"id": 645474, "title": "Green Mango Salad - Thai Side Dish"}], "offset": 0, "number": 3, "totalResults": 13
             }.to_json
              # https://github.com/bblimke/webmock/issues/449
              # .to_jsonを付けずにテストを実行したら、ハッシュはレスポンスで返せないとエラーになった
              # .to_jsonか.to_xmlしなさいとあったため、.to_jsonでJSON形式の文字列変換する
            )
  end

end