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

    # SpoonacularAPIからの出力がなかったら、トップページに遷移して、フラッシュメッセージを表示する
    if @spoonacular_api_result["results"].empty?
      redirect_to root_path, danger: "#{@search_summary_ja}で検索しましたが、レシピが見つかりませんでした"
    else
      # ログに出力して、ちゃんとSpoonacularAPIが返ってきているか確認する
      Rails.logger.info(@spoonacular_api_result.keys)
      Rails.logger.info(@spoonacular_api_result["results"]&.map { |recipe| recipe["title"] })
      Rails.logger.info(@search_summary_ja)
      Rails.logger.info(@spoonacular_api_result)

      # SpoonacularAPIの出力の中で、必要なkeyだけを取り出すためのメソッドを呼び出す(最終的には翻訳したデータを取り出す)
      instance_translate = LlmTranslate.new()
      @use_result = instance_translate.llm_translate(@spoonacular_api_result)
      Rails.logger.info(@use_result)
    end
  end
end
