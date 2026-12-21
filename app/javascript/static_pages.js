// JSが確実に実行されるために、ページがロードされたらJSを読み取るようにする
window.addEventListener("load", function() {

  const todayYourMood = document.getElementById("today-your-mood")
  const searchButton = document.getElementById("search-button")
  const textLimit200 = document.getElementById("text-limit-200")

  // searchButtonがなければ、returnすることで、以降のaddEventListenerを実行しないようにする
  // そうしなければ、毎度コンソールにエラーが発生する
  if (!searchButton) { return; }
  searchButton.addEventListener("click", () => {
    searchButton.textContent = "検索中！"
    todayYourMood.textContent = "✈️ AIが世界中からレシピを検索中! 1分程度かかります"
    textLimit200.textContent = null
  });
});