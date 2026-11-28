#!/usr/bin/env bash
# pack した tarball を別のディレクトリに入れ、使う側と同じ形で base と web を extends できるかを確かめる。
# files や exports の書き損じは、リポジトリの中のファイルを直接見ても気づけず、publish してから表に出るため、tarball で見る
set -euo pipefail

repo_dir=$(cd "$(dirname "$0")/.." && pwd)
tsc="$repo_dir/node_modules/.bin/tsc"
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

tarball=$(cd "$repo_dir" && npm pack --silent --pack-destination "$work_dir")

consumer="$work_dir/consumer"
mkdir -p "$consumer/src"
cd "$consumer"
npm init -y >/dev/null
npm install --silent --no-save --no-package-lock --ignore-scripts --legacy-peer-deps "$work_dir/$tarball"
echo 'export const value: number = 1;' > src/index.ts

for name in base web; do
  if [ "$name" = base ]; then
    # base は include を持たないので、使う側で足す
    echo "{\"extends\": \"@nagiyu/tsconfig/$name.json\", \"include\": [\"src\"], \"compilerOptions\": {\"noEmit\": true}}" > tsconfig.json
  else
    echo "{\"extends\": \"@nagiyu/tsconfig/$name.json\"}" > tsconfig.json
  fi

  config=$("$tsc" -p . --showConfig)
  # web の include は ${configDir} で使う側のディレクトリを起点にするので、tarball の置き場所 (node_modules) に向いていないことを見る
  if [ "$name" = web ] && ! grep -qF "\"$consumer/**/*.ts\"" <<<"$config"; then
    echo "::error::web の include が使う側のディレクトリを起点にしていない"
    echo "$config"
    exit 1
  fi

  "$tsc" -p .
  echo "ok: @nagiyu/tsconfig/$name.json"
done
