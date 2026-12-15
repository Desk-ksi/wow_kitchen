class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  before_action :configure_permitted_parameters, if: :devise_controller?
  add_flash_types :success, :danger

  # 月間利用上限額に到達
  rescue_from Anthropic::EnforcedSpendLimitReachedError, with: :limit
  # 現在の利用枠を超えた
  rescue_from Anthropic::Errors::RateLimitError, with: :limit
  # ネットワーク障害やタイムアウト
  rescue_from Anthropic::Errors::APIConnectionError, with: :connection_error
  # そのほかの様々なエラー
  rescue_from Anthropic::Errors::APIStatusError, with: :api_error

  private

  def limit(e)
    redirect_to root_path, danger: "エラーが発生しました。エラー対応まで少々時間がかかります"
    Rails.logger.error("#{e.message}")
  end

  def connection_error(e)
    redirect_to root_path, danger: "エラーが発生しました。時間をおいて再度試してください"
    Rails.logger.error("#{e.message}")
  end

  def api_error(e)
    redirect_to root_path, danger: "エラーが発生しました。エラー対応まで少々時間がかかることがあります"
    Rails.logger.error("エラーが発生しました")
    Rails.logger.error("#{e.type}")
    Rails.logger.error("#{e.message}")
    Rails.logger.error("#{e.class}")
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :nickname ])
  end
end
