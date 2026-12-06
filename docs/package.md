---
sources:
  - package.json
  - base.json
  - web.json
sources_hash: 21642f802f756d0b8de7d3540ff88e25b8c5b7eb17f1c6c1329a76746b8bd740
---

# 配るものと、その約束

`@nagiyu/tsconfig` は、TypeScript のプロジェクトが `extends` で読み込む tsconfig を 2 つ配る。すべてのプロジェクトの土台になる `base.json` と、Next.js のアプリ向けの `web.json` である。

## 配るもの

| パス | 中身 |
|---|---|
| `@nagiyu/tsconfig/base.json` | `compilerOptions` だけを持つ。`include`・`exclude`・`files` は持たない |
| `@nagiyu/tsconfig/web.json` | `base.json` を extends し、Next.js のアプリ向けの `compilerOptions` と、`include`・`exclude` を足す |

`exports` に書いたこの 2 つのパスだけを配る。拡張子を省いた `@nagiyu/tsconfig/web` では解決できない。

### `base.json`

- strict 系の検査をすべて有効にする。
- `module` と `moduleResolution` は、バンドラーや Next.js、Jest の変換を通す前提 (`esnext` と `bundler`) にしている。Node でそのまま ESM として動かす出力を作るなら、使う側で `nodenext` に上書きする。
- `isolatedModules` を有効にしているので、ファイル 1 つずつ変換するツールで壊れる書き方は型検査で止まる。
- `lib` を書いていないので、TypeScript が `target` (`ES2020`) から決める既定の `lib` になり、型の上では DOM の API も使える。Node だけで動くプロジェクトは、使う側で `lib` を書く。
- 出力先 (`outDir` など)、`lib`、`types`、`noEmit` は決めない。使う側で書く。
- `ignoreDeprecations: "6.0"` を持つので、TypeScript 6 で非推奨になったオプションを使う側が書いても、型検査は止まらない。

### `web.json`

- `base.json` の上に、ブラウザの `lib`、`react-jsx`、Next.js の TypeScript プラグインを足す。
- `noEmit` にしているので、tsc は型検査だけをする。変換は Next.js が行う。
- `include` と `exclude` は、`${configDir}` (extends した側の tsconfig があるディレクトリ) を起点にする。`include` は `.ts` と `.tsx` のすべてと、Next.js が生成する型。`exclude` は `node_modules`、`playwright.config.ts`、`tests/e2e`。

## 使う側が当てにしてよいこと

- `@nagiyu/tsconfig/base.json` と `@nagiyu/tsconfig/web.json` のパスは変えない
- `web.json` は `base.json` の上に足す形を保つ。`base.json` の設定は `web.json` にも効く
- `web.json` の `include` と `exclude` は、node_modules の中のこのパッケージの場所ではなく、使う側のディレクトリを起点にする
- 使う側でいま通っている型検査が落ちうる変更 (設定を足す・強める。型検査を厳しくする、`include` に足すなど) は、0.x の間は minor、1.0 からは major を上げる。落ちる箇所が増えない変更 (設定を外す・弱める、文書だけの変更) は patch を上げる。使う側は、自分で版を上げるまで変更の影響を受けない
- TypeScript `~6.0.3` で動く (`peerDependencies` に書いている)

## 理由

- **ファイルを 2 つに分ける**: 土台の設定はどのプロジェクトにも要り、Next.js 向けの設定はアプリだけに要るためである。Node のライブラリやバッチは `base.json` に `lib` や `types` を足して使う
- **`exports` を `.json` 付きの 2 つだけにする**: 配るパスを決めておけば、パッケージの中のほかのファイルを当てにされない。拡張子を省いた別名を足すと、同じものを指すパスが 2 つになる
- **`web.json` が `include` と `exclude` を持つ**: Next.js のアプリはどれも同じ並びのファイルを型検査するので、使う側ごとに書かなくて済むようにする。`${configDir}` を使うのは、extends した先の tsconfig から見たパスにするためである。パスをそのまま書くと、このパッケージの置き場所 (node_modules の中) から数えられてしまう
- **TypeScript を `~6.0.3` にする**: `ignoreDeprecations: "6.0"` は、TypeScript 5 以前では受け付けられない値である。`${configDir}` も TypeScript 5.5 から使える書き方である。範囲は、nagiyu の全体が立つ道具の版を決める `@nagiyu/toolchain` の範囲の中に収めている
- **`ignoreDeprecations` を持つ**: 外すと、非推奨のオプションを書いている使う側の型検査が止まる
