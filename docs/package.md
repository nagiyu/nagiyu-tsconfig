---
sources:
  - package.json
  - base.json
  - web.json
sources_hash: PLACEHOLDER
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

| 項目 | 値 | 使う側にとっての意味 |
|---|---|---|
| `strict` | `true` | strict 系の検査がすべて有効になる |
| `target` | `ES2020` | 出力は ES2020 の構文になる。`lib` を書いていないので、型の上では ES2020 と DOM の API が使える |
| `module` / `moduleResolution` | `esnext` / `bundler` | バンドラーや Next.js、Jest の変換を通す前提で解決する。Node でそのまま ESM として動かす出力を作るなら、使う側で `nodenext` に上書きする |
| `isolatedModules` | `true` | ファイル 1 つずつ変換するツール (SWC、esbuild など) で壊れる書き方を、型検査で止める |
| `esModuleInterop` | `true` | CommonJS のモジュールを default import できる |
| `resolveJsonModule` | `true` | `.json` を import できる |
| `skipLibCheck` | `true` | 依存の `.d.ts` は型検査しない |
| `forceConsistentCasingInFileNames` | `true` | import のパスの大文字・小文字の食い違いを止める |
| `ignoreDeprecations` | `"6.0"` | TypeScript 6 で非推奨になったオプションを、使う側が書いてもエラーにしない |

出力先 (`outDir` など)、`lib`、`types`、`noEmit` は決めない。使う側のプロジェクトごとに違うためである。

### `web.json`

`base.json` に次を足す。

| 項目 | 値 | 使う側にとっての意味 |
|---|---|---|
| `lib` | `dom`、`dom.iterable`、`esnext` | ブラウザの API と、最新の ECMAScript の型を使える |
| `noEmit` | `true` | tsc は型検査だけをする。変換は Next.js が行う |
| `jsx` | `react-jsx` | JSX を書ける。`React` を import しなくてよい |
| `allowJs` | `true` | `.js` のファイルも読み込む |
| `incremental` | `true` | 前回の型検査の結果を使い回す |
| `plugins` | `next` | エディタで Next.js の TypeScript プラグインが動く |

`include` と `exclude` は、`${configDir}` (extends した側の tsconfig があるディレクトリ) を起点にする。

- `include`: `next-env.d.ts`、すべての `.ts` と `.tsx`、Next.js が生成する `.next/types` と `.next/dev/types` の型
- `exclude`: `node_modules`、`playwright.config.ts`、`tests/e2e`

## 使う側が当てにしてよいこと

- `@nagiyu/tsconfig/base.json` と `@nagiyu/tsconfig/web.json` のパスは変えない
- `web.json` は `base.json` の上に足す形を保つ。`base.json` の設定は `web.json` にも効く
- `web.json` の `include` と `exclude` は、node_modules の中のこのパッケージの場所ではなく、使う側のディレクトリを起点にする
- 0.x の間は、使う側でいま通っている型検査が落ちうる変更 (設定を足す・強める。型検査を厳しくする、`include` に足すなど) は minor を上げる。落ちる箇所が増えない変更 (設定を外す・弱める、文書だけの変更) は patch を上げる。使う側は、自分で版を上げるまで変更の影響を受けない
- TypeScript 6 以上で動く (`peerDependencies` に書いている)

## 理由

- **ファイルを 2 つに分ける**: 土台の設定はどのプロジェクトにも要り、Next.js 向けの設定はアプリだけに要るためである。Node のライブラリやバッチは `base.json` に `lib` や `types` を足して使う
- **`exports` を `.json` 付きの 2 つだけにする**: 配るパスを決めておけば、パッケージの中のほかのファイルを当てにされない。拡張子を省いた別名を足すと、同じものを指すパスが 2 つになる
- **`web.json` が `include` と `exclude` を持つ**: Next.js のアプリはどれも同じ並びのファイルを型検査するので、使う側ごとに書かなくて済むようにする。`${configDir}` を使うのは、extends した先の tsconfig から見たパスにするためである。パスをそのまま書くと、このパッケージの置き場所 (node_modules の中) から数えられてしまう
- **TypeScript 6 以上にする**: `ignoreDeprecations: "6.0"` は、TypeScript 5 以前では受け付けられない値である。`${configDir}` も TypeScript 5.5 から使える書き方である
- **`ignoreDeprecations` を残す**: nagiyu-platform の `configs/tsconfig.base.json` の設定を、中身を変えずにパッケージにしたためである。外すと、非推奨のオプションを書いている使う側の型検査が止まる。どの使う側が当てにしているかは確かめていない
