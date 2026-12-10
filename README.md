# nagiyu-tsconfig

nagiyu で共通に使う tsconfig を、`@nagiyu/tsconfig` として配る。

| ファイル | 使いどころ |
|---|---|
| `base.json` | すべての TypeScript のプロジェクトの土台 |
| `web.json` | Next.js のアプリ。`base.json` を extends し、`include` と `exclude` も持つ |

## 使い方

```sh
npm install --save-dev @nagiyu/tsconfig typescript
```

```json
{
  "extends": "@nagiyu/tsconfig/web.json"
}
```

- TypeScript は `~6.0.3` が要る (`peerDependencies` の範囲。`@nagiyu/toolchain` の範囲に合わせている)
- `web.json` の `include` と `exclude` は `${configDir}` を起点にしているので、extends した tsconfig のあるディレクトリから数える
- `base.json` は `include` を持たないので、使う側で書く

運用ルール・skill・agent・docs の正本は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。

## docs のサイト

`docs/` の文書を、VitePress のサイト (`docs-site/`) で、このリポジトリの GitHub Pages に公開する。公開先は `https://nagiyu.github.io/nagiyu-tsconfig/`。

- PR では、`.github/workflows/check.yml` の `docs-site` ジョブが、サイトの lint・整形・テスト・型・ビルドを確かめる。文書が `docs/layout.json` の配置に当たらないと、ビルドが落ちる
- `develop` への push で、`.github/workflows/docs-pages-deploy.yml` が公開する
- `docs-site/` は、ルートとは別の npm プロジェクトである。サイトの依存を、配るパッケージの依存と lockfile に混ぜないためである
- 手元で見るときは、`docs-site/` で `npm ci` と `npm run dev` を実行する

## ブランチとリリース

- 既定のブランチは `develop`。作業ブランチから `develop` へ PR で入れる
- リリースするときは、`develop` から `release/vX.Y.Z` を切って `package.json` の `version` を上げ (`npm version X.Y.Z --no-git-tag-version` で `package-lock.json` もそろう)、`master` へ PR を出す
- `master` に入ると、その版が未公開なら npmjs.com へ publish される。公開済みなら何もしない
- 依存には、ほかのパッケージの公開済みの版だけを使う
- 開発の道具 (TypeScript など) は直接持たず、`@nagiyu/toolchain` を `devDependencies` に入れる。版の範囲は nagiyu-platform が決める
- 考え方は nagiyu-platform の [ブランチの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/branching.md) と同じ

## ライセンス

MIT と Apache-2.0 のどちらかを選んで使える (`MIT OR Apache-2.0`)。

- [MIT License](./MIT_LICENSE)
- [Apache License 2.0](./Apache_LICENSE)
