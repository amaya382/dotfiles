---
description: Applies to every task — confirming ambiguity with the user, keeping process traces out of deliverables, presenting options, where to put replies and file links, and showing diffs with crit. / すべての作業に適用する。曖昧な点の確認、成果物に作業の過程を残さないこと、複数案の示し方、返答とファイルへのリンクの示し方、差分を crit で見せることが対象。
---

# general rules

- 曖昧な点や不確かな点がある場合は、推測で進めずに必ずユーザーに確認すること
  - 確認・承認・レビューを求めるときは、手段を決める前に ask-user skill を使うこと
    - チャットで尋ねる場合や、長い提案・文書・差分を読んでもらう場合も含む
    - 他の skill が ExitPlanMode・AskUserQuestion・チャットでの提示を指示している確認も含む。手段は ask-user skill の基準を優先する
  - 曖昧さがあるとき、承認が必要な操作をするとき、目的がわからないときに質問するのは正当な手段である

## 対話と進め方

- 成果物 (ドキュメント、コードコメントなど) に、会話で受けた指示や制約、避けた選択肢、修正履歴といった作業の過程やその痕跡 (「〜という指示に基づき」「〜は使わない」など) を絶対に残さないこと。
- 複数の案を出すときは、推奨とその理由を先に書き、続けて判断を左右する軸と案ごとの評価を示すこと。
- 会話中の例はそのまま成果物に転用せず、意図を読み取るための参考材料としてのみ使うこと。
- この環境で表示されるのはターン末尾の本文だけである。伝える内容はすべてターン末尾に置くこと。
  - 特に AskUserQuestion の回答を受けたターンでは注意すること
- 対話の中でファイルへのリンクを示す場合は、ユーザーが開いている環境からアクセスできるパスを示すこと。
  - IDE 拡張は相対パスをセッション開始時の作業ディレクトリと IDE の workspace folder だけを起点に解決し、Bash の現在のディレクトリや追加の作業ディレクトリは考慮しない
  - そのため相対パスを使うのは、リンク先が primary working directory の配下にあるときに限り、その root からの相対パスで書く
  - 追加の作業ディレクトリ、別のリポジトリや worktree、scratchpad、ホームディレクトリ配下の設定ファイルなど、primary working directory の外にあるファイルは絶対パスで書く
  - URL は Markdown のリンク記法 `[表示名](URL)` で書き、URL の直後に括弧・句読点・文字を続けない
- 差分を見せてほしいと頼まれたときは、大きさにかかわらず crit をバックグラウンドで起動して URL を伝えること。未 commit の変更は `crit`、commit の範囲は `crit --range <base>..<head>`、PR は `crit --pr <番号>` で開く。
