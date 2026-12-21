class SearchesController < ApplicationController
  def create
    # app/services/llm_mood_changeで定義しているクラスをインスタンスにして、メソッドを使えるようにしている
    instance = LlmMoodChange.new()
    # llm_mood_changeに入力する情報をパラメーターから受け取っている
    mood = params[:mood]
    if mood.blank?
      redirect_to root_path, danger: "どんなものが食べたいかを入力して検索してください"
    # llmが出力したSpoonacularAPIに渡すハッシュをsessionに保存
    else
      session[:result] = instance.mood_change(mood)

      # llm_moodの後にSpoonacularAPIでレシピを取得するわけだが、そこで以前レシピを取得した時のsessionが残っていたら、
      # 以前取得したレシピを取得するロジックになっているため、ここでsessionをnilにしておく
      if session[:use_result_id]
        session[:use_result_id] = nil
      end

      # ちゃんとLLMが出力しているかの確認をするためにログにセッションを出力する
      Rails.logger.info(session[:result])
      redirect_to controller: :recipes, action: :index
    end
  end
end
