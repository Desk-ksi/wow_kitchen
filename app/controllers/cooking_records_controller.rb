class CookingRecordsController < ApplicationController
  # ログイン必須なコントローラーのため、ログインしているか確認。ログインしていなかったら、ログイン画面に遷移するようになっている
  before_action :authenticate_user!

  def new
    # 入力フォームを作るための モデル.new とレシピの情報を入れた@recipeをviewsに渡す
    @cooking_record = CookingRecord.new
    @recipe = Rails.cache.read(params[:recipe_id])
    if @recipe.nil?
      params_id = [ params[:recipe_id] ]
      instance_spoonacular_id = SpoonacularApiId.new()
      result = instance_spoonacular_id.spoonacular_api_get(params_id)
      if result["results"].empty?
        redirect_to recipes_path, danger: "レシピが見つかりませんでした。一覧から選び直してください"
      else
        instance_translate = LlmTranslate.new()
        translate_result = instance_translate.llm_translate(result)
        @recipe = translate_result[0]
        Rails.cache.write(params[:recipe_id], @recipe, expires_in: 1.hour)
      end
    end
  end
end
