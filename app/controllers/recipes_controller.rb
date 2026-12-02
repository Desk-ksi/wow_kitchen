class RecipesController < ApplicationController
  def index
    spoonacular_api_params = session[:result]
    session[:result] = nil
    # Spoonacularに渡すわけではない、ハッシュ（どんなふうに検索するか）を取り除いておく
    @search_summary_ja = spoonacular_api_params["summary_ja"]
    spoonacular_api_params.delete("summary_ja")
    # SpoonacularApiクラスをインスタンス化して、spoonacular_api_getメソッドを使えるようにする
    instance = SpoonacularApi.new()
    @spoonacular_api_result = instance.spoonacular_api_get(spoonacular_api_params)
    # ログに出力して、ちゃんとSpoonacularAPIが返ってきているか確認する
    Rails.logger.info(@spoonacular_api_result.keys)
    Rails.logger.info(@spoonacular_api_result["results"]&.map { |recipe| recipe["title"] })
    Rails.logger.info(@search_summary_ja)

    # SpoonacularAPIの出力の中で、必要なkeyだけを取り出すためのメソッドを呼び出す(最終的には翻訳したデータを取り出す)
    instance_translate = LlmTranslate.new()
    @result_use = instance_translate.llm_translate(@spoonacular_api_result)
    Rails.logger.info(@result_use[0].keys)
    Rails.logger.info(@result_use[1].keys)
  end
end
