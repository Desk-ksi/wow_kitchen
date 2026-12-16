module LlmChangeJapanese
  def llm_change_japanese
    WebMock.stub_request(:post, "https://api.anthropic.com/v1/messages")
           .with(body: hash_including({ system: /「材料と調味料を、日本のスーパーで買えるものに置き換える」担当です。/ }))
           .to_return_json(status: 200,
           body: { "content": [
             "text": recipe_change_ja.to_json,
             "type": "text"
           ] }.to_json
           )
  end

  private

  def recipe_change_ja
    {
      "extendedIngredients" => [ { "image" => "", "name" => "サザエ", "original" => "サザエ1キログラム" } ],
      "analyzedInstructions" => [
        { "name" => "第一工程", "steps" => [ { "number" => 1, "step" => "サザエを色々します", "ingredients" => [ { "name" => "これを使います", "image" => "" } ] } ] }
      ]
    }
  end
end
