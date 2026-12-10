---
name: ask-user
description: ユーザーに判断・確認・承認・レビューを求めるときに必ず使う。AskUserQuestion・ExitPlanMode・チャットでの質問の前に使い、crit のインラインコメントと AskUserQuestion のどちらで聞くかを決めて、その手順で聞く。他の skill の手順が確認を指示している場合や、長い提案・文書・差分をユーザーに読んでもらう場合も含む。Use whenever you need a decision, confirmation, approval, or review from the user — before calling AskUserQuestion or ExitPlanMode or asking in chat, including when another skill's step asks for it and when you hand the user a long proposal, document, or diff to read.
---

# ask-user

## 手段の選び方

質問はチャットの本文に書かず、crit か AskUserQuestion のどちらかで行う。チャットで聞こうとした質問にも同じ基準を当て、次のどれかに当てはまるなら crit、当てはまらなければ AskUserQuestion を使う。

- 読む量が多い：見出しが複数ある文章 (提案、計画、骨組み、草稿、完成した文書、調査や実験の報告) や、複数ファイルにまたがる差分または 20 行を超える差分を読んでもらう。
- 返答が特定の箇所に結びつく：ユーザーが本文や差分の特定の行を指して、判断・修正指示・質問を返すと見込まれる。
- 論点が複数ある：独立した論点が 2 つ以上あり、それぞれに答えてもらう。または選択肢が多い、各案の説明が長いなど、AskUserQuestion の選択肢に収まらない。選択肢と評価はファイルに書く。
- 往復が続く：同じ対象を直しては見てもらうラウンドが続くと見込まれる。

具体的には次の場面が当てはまる。

- 計画・設計案・提案の承認
- 文書の骨組み・草稿・完成稿の確認
- 調査や実験の結果を報告するとき
- PR のレビューコメントへの対応方針を相談するとき
- 他の人に渡す文書を artifact として publish する前 (crit で合意してから publish する)

対象のファイルがまだなければ書き出してから crit で示す。成果物の置き場所に書けないものは scratchpad に書く。

他の skill の手順が確認の手段 (ExitPlanMode での承認、AskUserQuestion、チャットへの全文提示など) を指定していても、手段はこの skill の基準で選び直す。その skill からは「何を確認するか」と「承認を得るまで進まない」という区切りだけを引き継ぐ。

AskUserQuestion を使う場面:

- 判断の対象がファイルに書く内容ではないとき（作業開始前の確認、目的の確認、worktree を切るかどうか）
- 操作の承認だけを求めるとき（commit、push、外部への送信、削除）
- 短い選択で答えられ、各案の説明が 1 行に収まるとき
- `command -v crit` が失敗するとき

commit や push の承認を AskUserQuestion で求めるときは、選択肢に「差分を crit で確認する」を入れる。選ばれたら、対象の変更差分を crit で開いてレビューを回し、終わったら改めて承認を求める。

1 回の確認に両方が含まれる場合は分ける。ファイル上の論点は crit で聞き、承認は AskUserQuestion で聞く。

## 質問の書き方

- 推奨とその理由を先に書き、続けて判断を左右する軸と案ごとの評価を書く。
- 1 つのコメントまたは質問には 1 つの論点だけを書く。
- 前後の会話を見なくても答えられるように、何を決めると何が変わるかを書く。
- 質問を TODO や注記として成果物の本文に書き込まない。質問は crit のコメントに置く。

## crit での手順

crit で聞くときは、ユーザーの明示的な指示を待たずに必ずレビューを開始する。コメントを置くだけで終わらせず、`--no-open` も付けない。コマンドの詳細は `crit:crit` と `crit:crit-cli` skill に従う。

1. 対象ファイルを書き終えてから `crit <file>...` を `run_in_background: true`、`timeout: 86400000` で起動し、表示された URL をユーザーに伝える。
    - crit はコメントのパスを起動時の cwd からの相対パスで照合する。起動とコメントは同じ cwd で行い、ファイルは相対パスで渡す。リポジトリ外のファイル (scratchpad など) は、そのファイルのディレクトリに `cd` してから起動する。
    - 起動時の出力 `Started crit daemon at ... (session <id>, ...)` の session ID を控え、以降の `crit comment` には `--session <id>` を付ける。複数のセッションが動いていると、付けない限りコメントを置けない。
2. `crit comment --author 'Claude Code'` で質問を置く。特定の箇所に関する質問は行コメント、ファイル全体や複数ファイルにまたがる質問はファイルコメントかレビューコメントにする。3 件以上は `--json --file` でまとめて置く。
    - `--json` の各要素は `{"file": "<相対パス>", "line": "41-49", "body": "..."}` の形にする。`path` や `start_line` / `end_line` は受け付けられても行に紐づかず、ファイルコメントになる。
    - 置いたあとに `crit comments --session <id> --json` を実行し、各コメントの `scope` が意図どおり (`line` なら `start_line` が 0 でない) であることを確かめてからユーザーに伝える。
3. ユーザーが Finish Review か Approve を押して `crit` が終了するまで待つ。終了したら stdout を読む。
4. 返信に応じて成果物を直し、各コメントに `--reply-to` で対応内容を返す。`--resolve` は付けない。
5. `crit` を再度起動して次のラウンドを待つ。Finish Review のあと、各質問コメントは返信と resolve の有無で次のように扱う。
    - 返信があり resolve されている: 返信の内容を反映したうえで、その論点は解消されたものとして扱う
    - 返信があり resolve されていない: 手順 4 に戻って議論を続ける
    - 返信がなく resolve されている: 推奨どおりで OK と回答されたものとして扱う
    - 返信がなく resolve されていない: 何もせず、次のラウンドで回答されるのを待つ
6. Approve が押されたら (stderr に `approved: true` が出る)、合意とみなして先へ進む。
