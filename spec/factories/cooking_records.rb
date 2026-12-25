FactoryBot.define do
  factory :cooking_record do
    # つまりcooking_recordを作成するためにはuserの情報が必要になる
    # 最初は user { FactoryBot.create(:user) } ですでにあるFactoryBotを使おうと思ったが、association を使う
    # association は、テストで build したときは user も build、create したときは user も create してくれる。create(:user) だと build のときも毎回保存してしまう
    # association :user をすることで、userに紐付いたcooking_recordを作ってくれる
    association :user
    recipe_id { 1 }
    recipe_title { "test" }
    recipe_image { "https://test.com" }
    score { 5 }
  end
end
