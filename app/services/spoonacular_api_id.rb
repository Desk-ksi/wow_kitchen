class SpoonacularApiId
  def spoonacular_api_get(spoonacular_api_params)
    # 配列で格納されているidを文字列に変換
    ids = spoonacular_api_params.join(",")
    # SpoonacularAPIに渡すために、{"パラメーター名" => "id,id,id"}のハッシュに変換する
    spoonacular_api_ids_params = Hash.new()
    spoonacular_api_ids_params["ids"] = ids

    spoonacular = Faraday.new(
      url: "https://api.spoonacular.com",
      params: spoonacular_api_ids_params,
      # https://spoonacular.com/food-api/docs#Authentication
      headers: { 'Content-Type': "application/json", "x-api-key": "#{Rails.application.credentials.dig(:spoonacular, :api_key)}" }
    ) do |faraday|
      # faradayでエラーを出すための設定も追加　https://lostisland.github.io/faraday/#/middleware/included/raising-errors
      faraday.response :raise_error
    end
    response_json = spoonacular.get("/recipes/informationBulk")
    # idsで調べたときの出力は各レシピデータが配列で入っているだけ（[0], [1], [2]）
    # spoonacular_apiの時は、{"results" => [[0], [1], [2]]}というハッシュの中にレシピデータが入っていた
    # この後に翻訳することになるが、すでに作成している処理を使い回せるように、ハッシュ["results"]の中にレシピデータが入っているように変換する
    response = Hash.new()
    # response_json.bodyはJsonの文字列で出力される。形はJsonだが、配列として書いてあるものをJsonにしている
    # これを配列に戻してあげないと、レシピデータが一つずつ取得できないから、JSON.parseで配列に直す
    response["results"] = JSON.parse(response_json.body)
    # 戻り値は最後の値になるため、ここでresponseを最後に呼ぶ
    response
  end
end
