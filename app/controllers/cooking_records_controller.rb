class CookingRecordsController < ApplicationController
  # ログイン必須なコントローラーのため、ログインしているか確認。ログインしていなかったら、ログイン画面に遷移するようになっている
  before_action :authenticate_user!

  def new
    # 入力フォームを作るための モデル.new とレシピの情報を入れた@recipeをviewsに渡す
    @cooking_record = CookingRecord.new
    instance = SpoonacularNilApiId.new()
    @recipe = instance.spoonacular_nil_api_id(params[:recipe_id])
    if @recipe.nil?
      redirect_to recipes_path, danger: "レシピが見つかりませんでした。一覧から選び直してください"
    end
    # @recipe = Rails.cache.read(params[:recipe_id])
    # if @recipe.nil?
    #   params_id = [ params[:recipe_id] ]
    #   instance_spoonacular_id = SpoonacularApiId.new()
    #   result = instance_spoonacular_id.spoonacular_api_get(params_id)
    #   if result["results"].empty?
    #     redirect_to recipes_path, danger: "レシピが見つかりませんでした。一覧から選び直してください"
    #   else
    #     instance_translate = LlmTranslate.new()
    #     translate_result = instance_translate.llm_translate(result)
    #     @recipe = translate_result[0]
    #     Rails.cache.write(params[:recipe_id], @recipe, expires_in: 1.hour)
    #   end
    # end
  end

  def create
    user = current_user
    @cooking_record = user.cooking_records.new(cooking_record_params)
    if @cooking_record.save
      redirect_to my_page_path, success: "記録が完了しました"
    else
      flash.now[:danger] = "記録に失敗しました。再度試してください"
      # renderはコントローラーに行くわけではない。直接指定したviewsを開く
      # ということは指定したviewsで使用しているインスタンス変数があれば、renderを呼ぶメソッドの中で用意しておかないといけない
      # 必要なのは@cooking_recordと@recipe
      @recipe = Hash.new()
      @recipe["id"] = cooking_record_params["recipe_id"]
      @recipe["title"] = cooking_record_params["recipe_title"]
      @recipe["image"] = cooking_record_params["recipe_image"]
      render :new, status: :unprocessable_entity
    end
  end

  private

  def cooking_record_params
    params.require(:cooking_record).permit(:recipe_id, :recipe_title, :recipe_image, :score)
  end
end
