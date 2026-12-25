class SpoonacularNilApiId
  def spoonacular_nil_api_id(params_id)
    # まずはキャッシュに保存されているか確認
    result_recipe = Rails.cache.read(params_id)
    # キャッシュになかったらnilが返されるため、nilだったらAPIからデータを取得する処理を行う
    if result_recipe.nil?
      # show関係はレシピのIDがURLのパス（/recipes/123）やquery（?recipe_id=123）に入っているため、paramsで受け取って、idからAPIを呼ぶ
      # apoonacular_api_id.rbは配列でデータが来ることを想定しているため、配列に直す（idで複数レシピデータを取得することを想定した処理のため）
      recipe_id = [ params_id ]
      instance_spoonacular_id = SpoonacularApiId.new()
      result = instance_spoonacular_id.spoonacular_api_get(recipe_id)
      # 結果がなかったとしても、ハッシュで出力されるため、["results"]の配列が空か確認する
      if result["results"].empty?
        # ここであえてnilを返す。そうすることで、出力の結果がnilだったら、redirect_toするように処理できる
        return nil
      else
        # 英語のレシピデータの必要な情報をLLMで翻訳する
        instance_translate = LlmTranslate.new()
        translate_result = instance_translate.llm_translate(result)
        # 出力は配列の中のハッシュ。viewsでは配列から取り出すのではなく、ハッシュのkeyでデータを取得していくため、ハッシュの形で出力する
        result_recipe = translate_result[0]
        Rails.cache.write(recipe_id, result_recipe, expires_in: 1.hour)
      end
    end
    return result_recipe
  end
end