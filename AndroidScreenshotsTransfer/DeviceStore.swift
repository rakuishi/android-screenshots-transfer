import Combine
import SwiftUI

/// 接続中の端末と、その端末上のファイル一覧を管理する。
@MainActor
final class DeviceStore: ObservableObject {
    @Published private(set) var serial: String?
    @Published private(set) var files: [MediaFile] = []
    @Published private(set) var error: String?
    @Published var kind: MediaKind = .screenshots {
        didSet {
            guard kind != oldValue else { return }
            files = []
            refresh()
        }
    }

    let thumbnails = ThumbnailLoader()

    private var refreshTask: Task<Void, Never>?

    init() {
        refresh()
    }

    /// 端末と一覧を取り直す。実行中の取得があればキャンセルし、古い結果で上書きしない。
    func refresh() {
        refreshTask?.cancel()
        let kind = self.kind
        refreshTask = Task {
            do {
                let serial = try await ADB.devices().first
                var files: [MediaFile] = []
                if let serial {
                    files = try await ADB.listFiles(serial: serial, kind: kind)
                }
                guard !Task.isCancelled else { return }
                self.serial = serial
                self.files = files
                self.error = nil
            } catch {
                guard !Task.isCancelled else { return }
                // 端末が抜かれた場合などに、古い一覧を表示し続けない
                self.serial = nil
                self.files = []
                self.error = error.localizedDescription
            }
        }
    }

    /// ファイルを端末へ送り、すべて終わってから一覧を更新する。
    func push(_ urls: [URL]) {
        guard let serial else { return }
        let pushDir = kind.pushDir
        Task {
            var failures: [String] = []
            for url in urls {
                do {
                    try await ADB.push(serial: serial, localURL: url, toDir: pushDir)
                } catch {
                    failures.append(error.localizedDescription)
                }
            }
            refresh()
            await refreshTask?.value
            // refresh の成功でエラー表示が消えないよう、更新後に設定する
            if !failures.isEmpty {
                error = failures.joined(separator: "\n")
            }
        }
    }
}
