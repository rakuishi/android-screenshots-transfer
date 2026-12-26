# <img src=".github/icon.png" width="40" height="40" alt="" align="top"> Android Screenshots Transfer

Android 端末のスクリーンショットと画面録画をサムネイル一覧で確認し、Finder へドラッグ＆ドロップで取り出せる macOS アプリです。内部では `adb` を呼んでいるだけなので、端末に専用アプリは必要ありません。

## 動作条件

- macOS 15.7 以降 / Xcode 27 以降（プロジェクトファイルが JSON 形式のため）
- Android SDK Platform Tools（`adb`）と、端末側の USB デバッグ有効化

`adb` のパスは [ADB.swift](AndroidScreenshotsTransfer/ADB.swift) で `~/Library/Android/sdk/platform-tools/adb` に決め打ちしています。別の場所に入れている場合は書き換えてください。

## コマンド

`make` だけを実行すると一覧が表示されます。

```bash
make build                    # Release ビルドして .app を build/ に取り出し、Finder で開く
make build DEST=/Applications # 保存先を指定
make install                  # Release ビルドして /Applications に入れ、起動（起動中なら先に終了）
make quit                     # 起動中のアプリを終了
make lint                     # swift-format でチェック（Xcode 同梱、ルールは .swift-format）
make format                   # swift-format で整形
```

## アイコンについて

Android ロボットは、Google が作成および提供している作品から複製または変更したものであり、[クリエイティブ・コモンズ 表示 3.0 ライセンス](https://creativecommons.org/licenses/by/3.0/deed.ja)に記載された条件に従って使用しています。
