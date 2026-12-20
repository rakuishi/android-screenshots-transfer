import Foundation
import Synchronization

/// adb コマンドの薄いラッパー。
nonisolated enum ADB {
    // 環境に合わせて調整
    static let path = "\(NSHomeDirectory())/Library/Android/sdk/platform-tools/adb"

    struct Failure: Error, LocalizedError, Sendable {
        let command: String
        let status: Int32
        let output: String

        var errorDescription: String? {
            output.isEmpty
                ? "adb \(command) が失敗しました（終了コード \(status)）"
                : "adb \(command) が失敗しました（終了コード \(status)）: \(output)"
        }
    }

    // MARK: - 実行

    /// adb を実行して出力を返す。
    /// 終了まで待つ処理は Swift Concurrency のスレッドを塞がないよう GCD 側で行う。
    @discardableResult
    static func run(_ args: [String]) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                continuation.resume(with: Result { try runBlocking(args) })
            }
        }
    }

    private static func runBlocking(_ args: [String]) throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = args
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        try process.run()
        // waitUntilExit より先に読み切らないとパイプが詰まる
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        let output = String(data: data, encoding: .utf8) ?? ""
        // adb サーバーが動いていないと、最初のコマンドがサーバーを立ち上げてこう出力する
        if output.contains("daemon started successfully") {
            startedServer.withLock { $0 = true }
        }
        guard process.terminationStatus == 0 else {
            throw Failure(
                command: args.joined(separator: " "),
                status: process.terminationStatus,
                output: output.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        return output
    }

    // MARK: - サーバー

    /// このアプリが adb サーバーを立ち上げたか。
    /// サーバーはアプリ終了後も常駐するが、Android Studio などと共有されるため、
    /// 自分で立ち上げたときだけ終了時に止める
    private static let startedServer = Mutex(false)

    /// アプリ終了時に呼ぶ。このアプリが立ち上げた adb サーバーなら止める（終了処理中なので同期で待つ）
    static func stopServerIfStartedByApp() {
        guard startedServer.withLock({ $0 }) else { return }
        _ = try? runBlocking(["kill-server"])
    }

    // MARK: - コマンド

    static func devices() async throws -> [String] {
        try await run(["devices"])
            .split(separator: "\n").dropFirst()   // 先頭行は "List of devices attached"
            .compactMap { line in
                let parts = line.split(separator: "\t")
                return (parts.count == 2 && parts[1] == "device") ? String(parts[0]) : nil
            }
    }

    static func listFiles(serial: String, kind: MediaKind) async throws -> [MediaFile] {
        var files: [MediaFile] = []
        for dir in kind.remoteDirs {
            // 引数は端末側シェルに空白連結で渡るため、空白を含むパスはクォートが必要
            let out: String
            do {
                out = try await run(["-s", serial, "shell", "ls", "-1", "'\(dir)'"])
            } catch let failure as Failure where failure.output.contains("No such file") {
                continue   // その端末に無いディレクトリ（機種差）
            }
            if out.contains("No such file") { continue }   // 終了コード 0 で返す adb 向け
            files += out.split(separator: "\n")
                .map { String($0).trimmingCharacters(in: .whitespaces) }
                .filter { kind.fileExtensions.contains(($0 as NSString).pathExtension.lowercased()) }
                .map { MediaFile(serial: serial, remotePath: "\(dir)/\($0)", kind: kind) }
        }
        // ファイル名がゼロ埋めタイムスタンプなので、名前降順 = 新しい順
        return files.sorted { $0.name > $1.name }
    }

    static func pull(_ file: MediaFile, to localURL: URL) async throws {
        try await run(["-s", file.serial, "pull", file.remotePath, localURL.path])
    }

    static func push(serial: String, localURL: URL, toDir remoteDir: String) async throws {
        try await run(["-s", serial, "push", localURL.path, remoteDir])
    }
}
