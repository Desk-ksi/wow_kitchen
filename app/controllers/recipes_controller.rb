class RecipesController < ApplicationController
  def index
    # キャッシュにデータがあればそこから取得->session[:use_result_id]があればそこからSpoonacularAPIを呼んで取得->spoonacular_api_paramsを使ってSpoonacularAPIから取得

    # キャッシュにレシピデータがあれば、キャッシュからデータを取得する
    # Rails.cache.readでキャッシュ内になかったとしても、エラーは返ってこない。キャッシュになければnilが返ってくる
    if session[:use_result_id]
      @use_result = session[:use_result_id].map { |id| Rails.cache.read(id) }

      # 他の人がキャッシュに保存しているかもしれないから、最大3つのレシピIDのキャッシュが全てあるか確認
      # なければレシピIDからspoonacularAPIを呼び出し、レシピを取得して、最後にキャッシュに書き込んでおく
      if @use_result.include?(nil)
        # ここから下はキャッシュには残っていない（1時間以上経過）だけど、sessionにレシピIDは残っているパターン
        # セッションに残っているIDをもとにレシピデータを取得
        @spoonacular_api_result = spoonacular_api_id_get(session[:use_result_id])

        # 取得したデータを必要なものだけにして、日本語に翻訳
        instance_translate = LlmTranslate.new()
        @use_result = instance_translate.llm_translate(@spoonacular_api_result)

        # レシピのidをkeyにして、レシピのデータをキャッシュに保存する(1時間制限)
        session[:use_result_id].each_with_index do |id, index|
          Rails.cache.write(id, @use_result[index], expires_in: 1.hour)
        end
      end
      Rails.logger.info(@use_result.map { |result| result["title"] })

    # セッションが残っていないパターン（トップページのmoodから検索する場合）
    else
      # ブックマークなどでrecipes#indexに突然訪れたユーザー対策。どのsessionも持っていない＝検索もしていない。前の検索から長い時間経っている
      if session[:result].blank?
        redirect_to root_path, danger: "検索を行なってください"

      else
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
          session[:use_result_id] = @use_result.map { |result| result["id"] }

          # レシピのidをkeyにして、レシピのデータをキャッシュに保存する(1時間制限)
          session[:use_result_id].each_with_index do |id, index|
            Rails.cache.write(id, @use_result[index], expires_in: 1.hour)
          end
        end
      end
    end
  end

  def show
    @use_result = Rails.cache.read(params[:id])
    if @use_result.nil?
      # ここから下は詳細ページでキャッシュ切れになったときに、params[:id]を使って、SpoonacularAPIを呼び出す。配列にしているのはAPIが受け取る形が配列の中の文字列だから
      # recipes#indexのように最大３件取得しようかとも思ったが、showまできて1時間経過は、このレシピを作ると決めた人とも思う。ということはrecipes#indexにもどることも少ないと思うし、1件取得のほうが早いと思う。
      params_id = [ params[:id] ]
      spoonacular_api_result =spoonacular_api_id_get(params_id)

      # spoonacularAPIにエラーがあった場合やURLに直接レシピのIDを書いて、存在しないIDを入力された場合。存在しない場合は、{"results" => []} から配列を持つから、empty?でtrueになる
      if spoonacular_api_result["results"].empty?
        redirect_to recipes_path, danger: "レシピが見つかりませんでした。一覧から選び直してください"
      else
        # 取得したデータを必要なものだけにして、日本語に翻訳
        instance_translate = LlmTranslate.new()
        @use_result = instance_translate.llm_translate(spoonacular_api_result)
        # 出力は配列で出てくる。でもshowのviewsに必要なのは、ハッシュのデータ。配列は1つしかデータが入っていないため、0で取り出す
        @use_result = @use_result[0]

        # レシピのidをkeyにして、レシピのデータをキャッシュに保存する(1時間制限)
        Rails.cache.write(params[:id], @use_result, expires_in: 1.hour)
      end
    end
  end

  def show_japanese
    # まずは材料、調味料変換後のデータがないか確認。あればそれを返す。keyはidに_ja追加で変換前のデータも残るようにしている
    @use_result = Rails.cache.read(params[:id] + "_ja")
    if @use_result.nil?
      # 変換後のデータなければ、変換前のデータを取得して、変換する。変換前さえもなければ、レシピ取得から始める
      use_result = Rails.cache.read(params[:id])
      if use_result.nil?
        # ここから下は詳細ページでキャッシュ切れになったときに、params[:id]を使って、SpoonacularAPIを呼び出す。配列にしているのはAPIが受け取る形が配列の中の文字列だから
        # recipes#indexのように最大３件取得しようかとも思ったが、showまできて1時間経過は、このレシピを作ると決めた人とも思う。ということはrecipes#indexにもどることも少ないと思うし、1件取得のほうが早いと思う。
        params_id = [ params[:id] ]
        spoonacular_api_result =spoonacular_api_id_get(params_id)

        # spoonacularAPIにエラーがあった場合やURLに直接レシピのIDを書いて、存在しないIDを入力された場合。存在しない場合は、{"results" => []} から配列を持つから、empty?でtrueになる
        if spoonacular_api_result["results"].empty?
          # redirect_toはその後の処理も行う。今回であれば材料や調味料を変換するブロックが行われる。それを防ぐためにredirectしたら処理を止める and return（redirectの処理の最後に書く）
          # 参考）https://pikawaka.com/rails/redirect_to#:~:text=%E4%BE%BF%E5%88%A9%E3%81%A7%E3%81%99%E3%81%AD%E3%80%82-,and,-return%E3%81%AE%E5%88%A5
          redirect_to recipes_path, danger: "レシピが見つかりませんでした。一覧から選び直してください" and return
        else
          # 取得したデータを必要なものだけにして、日本語に翻訳
          instance_translate = LlmTranslate.new()
          use_result = instance_translate.llm_translate(spoonacular_api_result)
          # 出力は配列で出てくる。でもshowのviewsに必要なのは、ハッシュのデータ。配列は1つしかデータが入っていないため、0で取り出す
          use_result = use_result[0]
          Rails.cache.write(params[:id], use_result, expires_in: 1.hour)
        end
      end
      # 日本語訳したものから、さらに材料や調味料を日本によくあるものに変換
      instance_change_japanese = LlmJapaneseChange.new()
      @use_result = instance_change_japanese.llm_japanese_change(use_result)
      # レシピのidをkeyにして、レシピのデータをキャッシュに保存する(1時間制限)
      Rails.cache.write(params[:id] + "_ja", @use_result, expires_in: 1.hour)
    end
  end

  private

  def spoonacular_api_id_get(ids)
    instance = SpoonacularApiId.new()
    instance.spoonacular_api_get(ids)
  end
end
