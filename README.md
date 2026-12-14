# freewnn-tools

<!-- SPDX-License-Identifier: GPL-2.0-or-later -->

FreeWnn の jserver に接続し、既存の辞書を検索・登録・削除・保存するコマンド群です。C と libwnn を使い、Emacs や WnnSync なしで利用できます。

| コマンド | 役割 |
| --- | --- |
| `wnn-dic-search` | 読みの完全一致検索。`-f` で頻度・使用禁止などの詳細を表示 |
| `wnn-dic-add` | 読み・表記・品詞を指定して1語登録 |
| `wnn-dic-delete` | 読み・表記・品詞が一致する1件を削除 |
| `wnn-dic-save` | 対象辞書と接続中の外部頻度ファイルを保存 |

`wnn-client.c` / `.h` は共通の接続・文字コード変換処理です。独立したコマンドではありません。

## ビルド

C コンパイラ、make、libwnn と開発用ヘッダが必要です。FreeBSD では libiconv も使います。

- FreeBSD: `ja-FreeWnn-lib` と `libiconv`。サーバは `ja-FreeWnn-server`。
- Ubuntu/WSL: `build-essential` と `libwnn-dev`。サーバは `freewnn-jserver`。

```sh
make
make check
```

実行ファイルは `build/` に作られます。`make check` は引数処理だけを確認し、jserver へ接続しません。FreeBSD の make と GNU make で解釈できる Makefile です。Linux での実ビルド・接続確認は今後実施します。

出力先やフラグは指定できます。

```sh
make BUILD_DIR=/path/to/build CFLAGS='-O2 -std=c11 -Wall -Wextra'
```

必要なら、管理者または書込み可能な配置先で `make install` を使えます。実行だけならインストールは不要です。

```sh
make install PREFIX="$HOME/.local"
```

## 接続先を指定する

対象は **jserver に存在する環境と、その環境に接続されている辞書** です。環境や辞書を自動作成しません。先に Tamago や別のクライアントで環境を設定し、一度変換してください。

- `-s`: サーバ。libwnn の `host:サーバー番号` 形式で、コロン以降はTCPポート直指定ではありません。
- `-e`: 既存の変換環境名。
- `-d`: jserver 側の辞書の絶対パス。

初版は WnnSync で使っていた実装を取り出したものです。省略時の値は `localhost`、環境 `skk`、辞書 `/usr/local/lib/wnn/ja_JP/dic/usr/skk/ud` のままなので、**自分の構成に合わせて `-e` と `-d` を明示してください**。Ubuntu/WSL では辞書ルートも異なります。汎用的な既定値への変更は今後の課題です。

## 使用例

以下は FreeBSD の環境 `skk` に接続済みの個人辞書を対象にする例です。

```sh
build/wnn-dic-search -s localhost -e skk \
  -d /usr/local/lib/wnn/ja_JP/dic/usr/skk/ud さかきばら

build/wnn-dic-search -f -s localhost -e skk \
  -d /usr/local/lib/wnn/ja_JP/dic/usr/skk/ud さかきばら
```

入出力は UTF-8。検索結果はTSVで、通常は読み・表記・品詞・頻度・単語番号を出力します。Wnn の文字コードに変換できない入力はエラーにします。`-f` の頻度は利用回数ではありません。

登録・削除・保存は `-n` で対象を確認できます。

```sh
build/wnn-dic-add -n -s localhost -e skk \
  -d /usr/local/lib/wnn/ja_JP/dic/usr/skk/ud \
  どうさかくにん 動作確認 名詞

build/wnn-dic-delete -n -s localhost -e skk \
  -d /usr/local/lib/wnn/ja_JP/dic/usr/skk/ud \
  どうさかくにん 動作確認 名詞

build/wnn-dic-save -n -s localhost -e skk \
  -d /usr/local/lib/wnn/ja_JP/dic/usr/skk/ud
```

`-n` を外すと変更要求を送ります。登録・削除では明示保存しないので、必要なら同じ接続先・環境・辞書を指定して `wnn-dic-save` を実行します。他のクライアントによる保存で変更がディスクへ書かれる場合もあります。

削除は固定候補の使用禁止と異なります。重複候補がある場合は、通常の頻度が低いもの、同頻度なら単語番号が小さいものから1件を選びます。使用禁止の語を含む重複を対象にするときは `-U` の明示指定が必要です。

タイムアウトなどで結果が不明な場合は、変更が成立した可能性があります。自動再送せず、検索して状態を確認してください。これらのコマンド単体での操作は、WnnSync の操作履歴へは記録しません。

各コマンドの終了コードは `-h` で確認できます。

## 出典と確認範囲

ソースは realskk の `sync-wnn-dic` 内で開発したCコマンド群から抽出しています。辞書本体、個人の同期記録、認証情報、Emacs設定、WnnSyncのサーバやクライアントコードは含みません。FreeWnn/libwnn は別途導入してください。

FreeBSD でのビルドと、元プロジェクトでの辞書操作に使ってきた実装です。Linux向けのビルド指定は用意していますが、初版の確認範囲にWindows/WSLでの実行確認は含めません。

解説は [FreeWnnのDokuWikiページ](https://www.sakaki.works/doku/doku.php?id=freewnn) にまとめています。

## ライセンス

GPL-2.0-or-later（GNU General Public License 第2版、またはそれ以降）。全文は [COPYING](COPYING) を参照してください。著作権表示は `Copyright (C) 2026 realskk` です。

このソフトウェアは無保証です。libwnn/FreeWnn 本体は同梱せず、それぞれの配布物に含まれるライセンスに従って別途導入します。
