window.addEventListener("load", function() {

  const recipeJapaneseChangeButton = document.getElementById("recipe-japanese-change-button");

  if(!recipeJapaneseChangeButton) { return; }
  recipeJapaneseChangeButton.addEventListener("click", () => {
    recipeJapaneseChangeButton.textContent = "変換中です! 時間をください"
  });
});