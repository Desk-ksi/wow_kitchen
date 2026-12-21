// Rails７以降は、gem turbo-railsが標準で入っていて、リンクで移動してもページ全体を読み込み直さない
// そのため"load"は最初の読み込みの時しか発生せず、リンクで移動したページではJSが作動しなかった（再読み込みすると作動する）
// "turbo:load"（最初の読み込みの時と新しいページが表示されるたびに発生）を入れることで
// これで、どのページから移動してきても、ページが表示されるタイミングで、addEventListenerが使えるようになった
// なお、JSは<head>内にあるが、type: "module"で読み込んでいるため、HTMLを読み込んだあとに実行される（要素が見つけられない原因ではない）
// 参考：　https://qiita.com/gon0821/items/3aaa4a252f7c936ca2bb
window.addEventListener("turbo:load", function() {

  const recipeJapaneseChangeButton = document.getElementById("recipe-japanese-change-button");

  if(!recipeJapaneseChangeButton) { return; }
  recipeJapaneseChangeButton.addEventListener("click", () => {
    recipeJapaneseChangeButton.textContent = "変換中です! 時間をください"
  });
});