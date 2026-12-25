class MyPagesController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = current_user
    @my_data = @user.cooking_records.all
  end
end
