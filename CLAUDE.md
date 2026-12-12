# CLAUDE.md

## 運用ルール

運用ルール・skill・agent・docs は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。
このリポジトリだけでセッションが始まったら、nagiyu-platform を add_repo で足して、その CLAUDE.md を読むこと。

## このリポジトリ固有のこと

- 配る設定の中身 (`base.json` と `web.json`) を変えると、使う側すべての型検査が変わる。変えるときは、何が変わるかを PR に書く
- `files` と `exports` を変えたら `npm run check:package` で確かめる。pack した tarball から extends できるかを見ている
- `docs/` の文書は frontmatter の `sources` に出典を持ち、`sources_hash` で出典のコードに追従しているかを PR で検査する (`.github/workflows/docs-sources.yml`)。出典のコードを変えたら、文書の本文が今のコードと合っているかを確かめ、push の前に手元でハッシュを計算して書く。計算の仕方は nagiyu-workflows の README の「sources_hash の更新」にある。PR のコメントに出る値は、検査が落ちたときの確かめに使う
