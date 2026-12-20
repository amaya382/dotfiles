---
trigger: always_on
description: Applies before `git commit` or `git push`, and when writing a commit message. / `git commit`・`git push` の直前、および commit message を書くときに適用する。
---

# rules for git

- 指示があるまで git commit や git push はしないこと
  - git commit や git push が必要なときは、都度必ずユーザーの承認を得ること (手段は ask-user skill に従う)
- commit message は conventional commits に従い英語で書くこと
- 作業開始前に、必ずデフォルトブランチを pull して最新の状態にすること
