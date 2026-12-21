// JSの読み込みが、ページのbodyよりも上にあるためwindow.addEventListener("load", function() {}を入れないと、要素を見つけられない
// 上記は古い書き方だった。Rails７以降は、gem turbo-railsが標準で入っている
// "turbo:load"（最初の読み込みの時と新しいページが表示されるたびに発生）を入れることで
// これで、ページが表示されるタイミングで、addEventListenerが使えるようになった
// 参考：　https://qiita.com/gon0821/items/3aaa4a252f7c936ca2bb
window.addEventListener("turbo:load", function() {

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