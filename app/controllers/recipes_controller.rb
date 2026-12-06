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
      # SpoonacularAPIの出力の中で、必要なkeyだけを取り出すためのメソッドを呼び出す(最終的には翻訳したデータを取り出す)
      instance_translate = LlmTranslate.new()
      @use_result = instance_translate.llm_translate(@spoonacular_api_result)

      # キャッシュのkeyにするためのレシピのIDを取得し、セッションに保存する
      session[:use_result_id] = @use_result.map { |result| result["id"]}

      # レシピのidをkeyにして、レシピのデータをキャッシュに保存する(1時間制限)
      session[:use_result_id].each_with_index do |id, index|
        @use_result_cache = Rails.cache.write(id, @use_result[index], expires_in: 1.hour)
      end

      # @use_resultにキャッシュから読み込んだレシピデータを配列で入れておく
      @use_result = session[:use_result_id].map { |result_id| Rails.cache.read(result_id) }
    end
  end
end
