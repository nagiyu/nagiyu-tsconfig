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

- TypeScript は 6 以上が要る (`ignoreDeprecations: "6.0"` を持つため)
- `web.json` の `include` と `exclude` は `${configDir}` を起点にしているので、extends した tsconfig のあるディレクトリから数える
- `base.json` は `include` を持たないので、使う側で書く

運用ルール・skill・agent・docs の正本は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。

## ブランチとリリース

- 既定のブランチは `develop`。作業ブランチから `develop` へ PR で入れる
- リリースするときは、`develop` から `release/vX.Y.Z` を切って `package.json` の `version` を上げ (`npm version X.Y.Z --no-git-tag-version` で `package-lock.json` もそろう)、`master` 向けと `develop` 向けの 2 つの PR を出す
- `master` に入ると、その版が未公開なら npmjs.com へ publish される。公開済みなら何もしない
- publish は `.github/workflows/publish.yml` から trusted publishing (OIDC) で行う。npmjs.com の Trusted Publisher はこのファイル名で照合するので、名前を変えない
- 依存には、ほかのパッケージの公開済みの版だけを使う
- 考え方は nagiyu-platform の [ブランチの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/branching.md) と同じ

## ライセンス

MIT と Apache-2.0 のどちらかを選んで使える (`MIT OR Apache-2.0`)。

- [MIT License](./MIT_LICENSE)
- [Apache License 2.0](./Apache_LICENSE)
