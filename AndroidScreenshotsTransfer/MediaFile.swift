import CryptoKit
import Foundation

/// 端末上のスクリーンショットまたは画面録画 1 件。
nonisolated struct MediaFile: Identifiable, Hashable, Sendable {
    let serial: String
    let remotePath: String
    let kind: MediaKind

    /// 端末をつなぎ替えても別ファイルとして扱えるよう、シリアルも含める。
    var id: String { "\(serial):\(remotePath)" }
    var name: String { (remotePath as NSString).lastPathComponent }
    var isVideo: Bool { kind == .movies }

    /// ディスクキャッシュ用のファイル名。端末側の名前をそのまま使うと
    /// 別ディレクトリ・別端末の同名ファイルが衝突するため、id のハッシュにする。
    var cacheFileName: String {
        let hash = SHA256.hash(data: Data(id.utf8))
            .prefix(8).map { String(format: "%02x", $0) }.joined()
        let ext = (name as NSString).pathExtension.lowercased()
        return ext.isEmpty ? hash : "\(hash).\(ext)"
    }
}
