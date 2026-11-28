module LlmMoodChangeStub
  
  def llm_mood_change_stub
    # 他のシステムテストがテストできるように、全体はspec/rails_helper.rb WebMock.allow_net_connect!で許可している
    # スタブを正確に使うと、WebMockはAPIにリクエストを送らず、スタブを実行する
    # https://platform.claude.com/docs/en/api/cli/beta/messages/create
    # リクエストの送り先（これでどの機能を使うか決まっている）。BASE_URL+使っている機能のURL。そして、リクエストの種類（POST）
    WebMock.stub_request(:post, "https://api.anthropic.com/v1/messages")
            # リクエストに対する偽のclaudeのレスポンス。レスポンスの基本形を公式で見て、必要なところをレスポンスとして指定する
            # .to_return だと、返事がJSONだとSDKに伝わらず、読み取れずにエラーになった
            # レスポンス本体である、bodyがjsonになっているため、レスポンスはjsonだと伝えないといけない
            # それを伝えるために、.to_return_jsonとしている
            .to_return_json(status: 200,
              body: { "content": [
                # このLLMへのリクエストは文字列を返す。ただLLMにJSONで返すように指示しているため、以下のような出力になる（コンソールで確認）
                "text": "{ \"bad\": \"false_message\", \"query\": \"barbecue\", \"cuisine\": \"American\", \"type\": \"main course\" }",
                "type": "text",
              ] }.to_json
              # https://github.com/bblimke/webmock/issues/449
              # .to_jsonを付けずにテストを実行したら、ハッシュはレスポンスで返せないとエラーになった
              # .to_jsonか.to_xmlしなさいとあったため、.to_jsonでJSON形式の文字列変換する
            )
  end
end

