# Android Screenshots Transfer

Android 端末のスクリーンショットと画面録画をサムネイル一覧で確認し、Finder へドラッグ＆ドロップで取り出す macOS アプリ。内部では `adb` を呼んでいるだけで、端末に専用アプリは不要。

## 動作条件

- macOS 15.7 以降 / Xcode 27 以降（プロジェクトファイルが JSON 形式のため）
- Android SDK Platform Tools（`adb`）と、端末側の USB デバッグ有効化

`adb` のパスは [ADB.swift](AndroidScreenshotsTransfer/ADB.swift) で `~/Library/Android/sdk/platform-tools/adb` に決め打ちしている。別の場所に入れている場合は書き換える。

## コマンド

`make` だけを実行すると一覧が出る。

```bash
make build                    # Release ビルドして .app を build/ に取り出し、Finder で開く
make build DEST=/Applications # 保存先を指定
make lint                     # swift-format でチェック（Xcode 同梱、ルールは .swift-format）
make format                   # swift-format で整形
```
