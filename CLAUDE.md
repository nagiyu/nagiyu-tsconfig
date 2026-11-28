# CLAUDE.md

## 運用ルール

運用ルール・skill・agent・docs は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。
このリポジトリだけでセッションが始まったら、nagiyu-platform を add_repo で足して、その CLAUDE.md を読むこと。

## このリポジトリ固有のこと

- 配る設定の中身 (`base.json` と `web.json`) を変えると、使う側すべての型検査が変わる。変えるときは、何が変わるかを PR に書く
- `files` と `exports` を変えたら `npm run check:package` で確かめる。pack した tarball から extends できるかを見ている
