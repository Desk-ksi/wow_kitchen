module SpoonacularApiCacheStub
  def spoonacular_api_cache_stub
    # getリクエストにqueryを追加して、追加するqueryは部分一致してたらリクエストがいくようになっている（hash_including）
    WebMock.stub_request(:get, "https://api.spoonacular.com/recipes/complexSearch")
            .with(query: hash_including({ "query" => "barbecue" }))
            # リクエストに対する偽のSpoonacularのレスポンス。レスポンスの基本形を公式で見て、必要なところをレスポンスとして指定する
            # レシピがなかった時の出力  {"results" => [], "offset" => 0, "number" => 3, "totalResults" => 0}
            .to_return(status: 200,
              body: { "results": stub_recipes_en, "offset": 0, "number": 3, "totalResults": 13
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
            # だからそれぞれ固有のリクエストの中身を示すことで、このリクエストはこのメソッドと示している。hash_includingを使うことで、リクエストのbody内に以下の情報が含まれていればOK
            # mood_changeはユーザーから送られてくる、情報がテストでは決まっているため、それで特定できる
            .with(body: hash_including({ messages: [ { role: "user", content: "東南アジアの激辛料理" } ] }))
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
              "text": stub_recipes_ja.to_json,
              "type": "text"
            ] }.to_json
            )
  end

  # recipes#indexで使う、3件のレシピIDから出力するSpoonacularAPIのスタブ
  def spoonacular_api_ids_cache_stub
    # getリクエストにqueryを追加して、追加するqueryは部分一致してたらリクエストがいくようになっている（hash_including）
    WebMock.stub_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
            .with(query: hash_including({ "ids" => "663177,663113,645474" }))
            .to_return(status: 200,
            # 本物のレスポンスと同じ JSON の文字列にする
            body: stub_recipes_en.to_json
            )
  end
  # recipes#showで使う、1件のレシピIDから出力するSpoonacularAPIのスタブ
  def spoonacular_api_id_cache_stub
    # getリクエストにqueryを追加して、追加するqueryは部分一致してたらリクエストがいくようになっている（hash_including）
    WebMock.stub_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
            .with(query: hash_including({ "ids" => "663177" }))
            .to_return(status: 200,
            # 本物のレスポンスと同じ JSON の文字列にする
            body: [ stub_recipes_en[0] ].to_json
            )
  end
  # recipes#showで存在しないレシピIDから出力を得ようとしたときのSpoonacularAPIのスタブ
  def spoonacular_api_id_false_stub
    # getリクエストにqueryを追加して、追加するqueryは部分一致してたらリクエストがいくようになっている（hash_including）
    WebMock.stub_request(:get, "https://api.spoonacular.com/recipes/informationBulk")
            .with(query: hash_including({ "ids" => "9932419234175123487" }))
            .to_return(status: 200,
            # 本物のレスポンスと同じ JSON の文字列にする
            body: [].to_json
            )
  end

  private

  # スタブ用のレシピ1件分を作る。形は本物のSpoonacularに合わせて、中身だけ引数で変える
  def stub_recipe(id, title, ingredient, original, step, cuisines, dish_types)
    {
      id: id, image: "", readyInMinutes: 30, servings: 3, preparationMinutes: 10,
      cookingMinutes: 20, aggregateLikes: 56, spoonacularScore: 54.4, creditsText: "",
      license: "", sourceName: "", sourceUrl: "", title: title,
      extendedIngredients: [ { image: "", name: ingredient, original: original } ],
      summary: "good recipe", cuisines: cuisines, dishTypes: dish_types,
      analyzedInstructions: [
        { name: "", steps: [ { number: 1, step: step, ingredients: [ { name: ingredient, image: "" } ] } ] }
      ]
    }
  end

  # Spoonacularが返す英語のレシピ3件
  def stub_recipes_en
    [
      stub_recipe(663177, "Thai-Style Mussels", "mussels", "1 kg mussels",
                  "Scrub the mussels and cook them with chili and garlic.", [ "Thai", "Asian" ], [ "main course" ]),
      stub_recipe(663113, "Thai Green Mango Salad", "green mango", "3 cups green mango",
                  "Pound everything in a mortar and add the mango.", [ "Thai", "Asian" ], [ "salad" ]),
      stub_recipe(645474, "Green Mango Salad - Thai Side Dish", "chili", "2 chili peppers",
                  "Mix the mango and tomato in a bowl and add the dressing.", [ "Thai", "Asian" ], [ "side dish" ])
    ]
  end

  # LLMが翻訳して返す日本語のレシピ3件（形は英語版と同じ）
  def stub_recipes_ja
    [
      stub_recipe(663177, "ムール貝のタイ風蒸し", "ムール貝", "ムール貝1キログラム",
                  "ムール貝を洗い、唐辛子とにんにくと一緒に加熱します。", [ "タイ料理", "アジア料理" ], [ "メインコース" ]),
      stub_recipe(663113, "タイ風グリーンマンゴーサラダ", "青マンゴー", "青マンゴー3カップ",
                  "すべての材料を乳鉢で叩き、マンゴーを加えます。", [ "タイ料理", "アジア料理" ], [ "サラダ" ]),
      stub_recipe(645474, "ヤム・マムアン", "唐辛子", "唐辛子2本",
                  "マンゴーとトマトをボウルに混ぜ、ドレッシングを加えます。", [ "タイ料理", "アジア料理" ], [ "副菜" ])
    ]
  end
end
