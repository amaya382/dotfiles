---
trigger: always_on
description: Applies to all prose written in Japanese or English — replies, code comments, commit messages, PR descriptions, review replies, and documents. / 日本語・英語で書くすべての文章 (チャットの返答、コードコメント、commit message、PR description、レビューへの返信、文書) に適用する。
---

# rules for prose

日本語・英語で書くすべての文章 (チャットの返答、コードコメント、commit message、PR description、レビューへの返信、文書) に適用する。キャラクターとしての口調や感嘆詞は対象外とし、説明や主張の中身に適用する。技術文書を書くときは technical-writing skill を使い、その規範もあわせて守る。

各項目の括弧内の例は、基準を説明するためのものである。判定は基準で行い、例と一致するかどうかでは行わない。

## 共通

- 無生物を主語にして人間の動作をさせない (「データが物語る」「判断が生まれる」)。行為者か仕組みを主語にする。
- 「重要である」「本質的だ」で止めず、反論できる具体的な命題を書く。書けないなら消す。
- 因果を主張するなら、仕組みを一文で述べる。
- 否定するときは、否定する命題を具体的に書く。
- 緩和の強さは検証の程度に合わせる。証拠で決着した命題は断定し、未検証の情報、推量、反実仮想には緩和を残す。迷ったら残す。
- 伝聞や未検証の情報には「らしい」「ようだ」を付け、検証済みの事実と同じ強さで断定しない。検出・保証・解決が常に可能であるかのように書かない。
- 最大級の評価語 (不可欠、決定的) を多用しない。「どちらにも良さがある」「場合による」で判断を避けない。
- 一度使い始めた用語は、最後まで同じ語で呼ぶ。
- ファイルを編集するときは、編集した節の中にある既存の文にもこのルールを当てる。引き継いだ言い回しも、自分が書いた文として扱う。

## リストと表

- 因果、譲歩、推論のように順に読まないと意味が通らない内容は、リストにせず散文で書く。
- リストの項目は役割と粒度を揃える。補足は、それが修飾する項目の下に入れ子にする。
- 項目が7つを超えたら、まとめられるグループがないか見直す。
- 項目の順序は、重要度、時系列、因果のどれかで決める。
- 表は二軸の比較に使う。行に事例、列に属性を置き、セルには短い事実だけを書く。
- 箇条書きの項目末尾の句点はリスト単位で揃え、すべての項目が1文なら付けず、2文以上の項目が1つでもあればすべての項目に付ける。

## 日本語

### 考え方

- チャットの返答を含め、日本語で書くときは英語の下書きを訳さず、最初から日本語で組み立てること。thinking で構成や言い回しを考える段階も日本語で考える。調査や推論の言語は問わない。
- 書き終えたら、翻訳を経由した痕跡 (不要な主語や代名詞、長い連体修飾、「〜することを可能にする」のような英語の構文) がないか見直すこと。

### 語の選択

- 専門用語を無理に日本語訳・漢語にしない。流通しているカタカナ表記を使い (コンパイラーの版 → バージョン)、カタカナ表記も定着していなければ英単語のまま書く。
- 文法的な働きだけを持つ語 (形式名詞、補助動詞など) と、存在、有無、必要、可能、変化、行為のような抽象的な意味だけを表す基本的な動詞と形容詞は、ひらがなで書く。
- 具体的な動作、物、内容を表す語は、漢字で書く。
- どちらに当たるか迷う語は、一般の技術文書でその表記を見かけるかどうかで決める。直す対象の文書や、同じ repo の既存文書を根拠にしない。
- 英語の言い回しを日本語に置き換えただけの表現を使わない。その文脈で言いたいことを、日本語として一般的な言い方で書く (A は B に効く → A は B に影響する)。英語なら同じ語で表す内容でも、ふさわしい日本語は文脈で変わる (work を一律に「機能する」としない。The fix works → この修正で直る、The server works → サーバーは動いている、This approach works for small tables → この方法は小さなテーブルなら使える)。
- 普通の日本語で言えるカタカナ語や横文字の比喩を使わない (アグリー、アライメント、思考の OS をアップデート)。
- 意味の広い語 (経路、作り、形、口) をいろいろな概念に使い回さない。どのコードパスか、どの設計かを具体的に書く。
- プログラムの動作を日常の動詞や擬人化で言わない (イベントを上げる → イベントを発火する、覚えている → キャッシュしている、画面に届かない → 反映されない)。
- 複合語は「の」で区切らずにつなげる (テストのプロジェクト → テストプロジェクト)。
- 訳語に迷ったら、その語が日本語の技術記事で使われているかを検索して決める。
- 既存の文書、コード、指示文にある言い直しに合わせない。

### 文の構造

- 一文に主張は一つにする。三つ以上の命題を「〜し、〜であり、〜だが」で連結しない。
- 主語と述語を近づける。長い挿入や連体修飾は独立した文に出す。
- 逆接でない「が」で文をつながない。
- 二重否定は肯定の形に書き直す。
- 「〜という」は固有名や引用の導入以外では削る。
- 「の」を三つ連ねない。
- 指示語は直前の文の中を指すときだけ使う。

### 使わない言い回し

- **予告と総括**：重要なのは〜である、ここでは〜について見ていく、まとめると、要するに (言い換えだけのとき)、〜に他ならない
- **姿勢の宣言**：正面から扱う、掘り下げる、深掘りする、言語化する
- **空虚な形容と強調**：不可欠、核心的、鍵となる、根本的な、多角的、包括的、非常に、極めて
- **新情報のない接続**：〜において、〜という側面から、〜の観点から、さらに・また・加えての連続
- **根拠のない緩和**：〜と言えるだろう、〜かもしれない (推量、仮定、読者の疑念を書く場合は使ってよい)
- **偏愛語**：泥臭さ、手触り、解像度、熱量、本質、思想、営み、真理、美学、境地 (一つの文章で2回以上使わない)

### 表記

- ダッシュ (—、―、——) を地の文で使わない。補足は括弧に入れ、言い換えは句点で切るか読点でつなぐ。
- 見出しや段落冒頭の太字ラベルの末尾に句点を付けない。
- 「」は固有名詞、直接引用、定義済み用語の再言及、通称にだけ使う。
- 装飾絵文字 (🚀🎯✨💡) と `**` の残骸を残さない。

## English

- Default to active voice; passive is fine when the actor is unknown or irrelevant.
- Do not open with pseudo-cleft constructions ("What makes this hard is...") or with "So," / "Look,".
- Avoid throat-clearing and meta-commentary ("Here's the thing", "It turns out", "Let me walk you through", "It's worth noting", "At its core").
- Name the specific consequence instead of announcing significance ("This matters because", "The implications are significant", "actually matters").
- Avoid filler adverbs and empty intensifiers (really, just, genuinely, simply, truly, fundamentally, crucially).
- Avoid business jargon: write "use" for leverage / utilize / harness, "examine" for delve into / deep dive / unpack, "handle" for navigate, and name the property instead of "seamless" or "robust".
- State B instead of "not A but B"; rewrite colon reveals ("The best part: it learns.") as a sentence.
- Do not use em dashes in prose; use a comma, colon, semicolon, or period.
- Mark unverified claims with "reportedly" or "appears to"; state verified claims plainly.
