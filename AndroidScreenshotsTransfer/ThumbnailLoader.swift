import AppKit

/// サムネイルを メモリキャッシュ → ディスク（未取得なら pull）→ 縮小 の順に解決する。
@MainActor
final class ThumbnailLoader {
    /// サムネイルの最大辺（pt 120 × Retina 想定）
    private let maxPixel: CGFloat = 320
    private let cacheDir: URL
    private let memoryCache = NSCache<NSString, NSImage>()
    /// 同じファイルを同時に要求されても pull が 1 回で済むよう、実行中の処理を共有する
    private var inFlight: [MediaFile.ID: Task<NSImage?, Never>] = [:]

    init(cacheDir: URL = FileManager.default.temporaryDirectory.appendingPathComponent("adb-screenshots")) {
        self.cacheDir = cacheDir
        try? FileManager.default.createDirectory(at: cacheDir, withIntermediateDirectories: true)
    }

    func thumbnail(for file: MediaFile) async -> NSImage? {
        let key = file.id as NSString
        if let cached = memoryCache.object(forKey: key) { return cached }
        if let running = inFlight[file.id] { return await running.value }

        let cacheDir = self.cacheDir
        let maxPixel = self.maxPixel
        let task = Task {
            let jpeg = await Task.detached(priority: .utility) {
                await Self.makeJPEG(for: file, cacheDir: cacheDir, maxPixel: maxPixel)
            }.value
            return jpeg.flatMap(NSImage.init(data:))
        }
        inFlight[file.id] = task
        let image = await task.value
        inFlight[file.id] = nil
        if let image { memoryCache.setObject(image, forKey: key) }
        return image
    }

    private nonisolated static func makeJPEG(
        for file: MediaFile, cacheDir: URL, maxPixel: CGFloat
    ) async -> Data? {
        let dest = cacheDir.appendingPathComponent(file.cacheFileName)
        if !FileManager.default.fileExists(atPath: dest.path) {
            // 一時ファイルに pull してから移動し、書きかけのファイルを読まないようにする
            let partial = cacheDir.appendingPathComponent(UUID().uuidString + ".part")
            do {
                try await ADB.pull(file, to: partial)
                try FileManager.default.moveItem(at: partial, to: dest)
            } catch {
                try? FileManager.default.removeItem(at: partial)
                return nil
            }
        }
        switch file.kind {
        case .screenshots: return Thumbnailer.downsampledJPEG(at: dest, maxPixel: maxPixel)
        case .movies: return await Thumbnailer.downsampledVideoJPEG(at: dest, maxPixel: maxPixel)
        }
    }
}
