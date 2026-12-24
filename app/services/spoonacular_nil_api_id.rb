class SpoonacularNilApiId
  def spoonacular_nil_api_id(params_id)
    result_recipe = Rails.cache.read(params_id)
    if result_recipe.nil?
      recipe_id = [ params_id ]
      instance_spoonacular_id = SpoonacularApiId.new()
      result = instance_spoonacular_id.spoonacular_api_get(recipe_id)
      # 結果がなかったとしても、ハッシュで出力されるため、["results"]の配列が空か確認する
      if result["results"].empty?
        return nil
      else
        instance_translate = LlmTranslate.new()
        translate_result = instance_translate.llm_translate(result)
        result_recipe = translate_result[0]
        Rails.cache.write(recipe_id, result_recipe, expires_in: 1.hour)
      end
    end
    return result_recipe
  end
end