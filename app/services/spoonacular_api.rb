class SpoonacularApi
  def spoonacular_api_get(spoonacular_api_params)
    # 画像・調理時間・人数・元サイトの情報を取得
    # 以下のパラメーターの追加は、必ず必要なため機械的に入れる
    spoonacular_api_params.store("addRecipeInformation", true)
    # 手順を取得
    spoonacular_api_params.store("addRecipeInstructions", true)
    # 材料(分量つき)を取得
    spoonacular_api_params.store("fillIngredients", true)
    spoonacular_api_params.store("number", 3)

    spoonacular = Faraday.new(
      url: "https://api.spoonacular.com",
      params: spoonacular_api_params,
      # https://spoonacular.com/food-api/docs#Authentication
      headers: { 'Content-Type': "application/json", "x-api-key": "#{Rails.application.credentials.dig(:spoonacular, :api_key)}" }
    ) do |faraday|
      # faradayでエラーを出すための設定も追加　https://lostisland.github.io/faraday/#/middleware/included/raising-errors
      faraday.response :raise_error
    end
    response_json = spoonacular.get("/recipes/complexSearch")
    # jsonをハッシュに変換するメソッド。JSON.parse()
    # jsonだと文字列みたいなものだから、メソッドなどが使えないから、ここで一旦ハッシュにしている
    response = JSON.parse(response_json.body)
  end
end
