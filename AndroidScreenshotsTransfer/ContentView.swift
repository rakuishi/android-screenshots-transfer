import SwiftUI

struct ContentView: View {
    @State private var store = DeviceStore()

    var body: some View {
        // ツールバーの Liquid Glass 越しに写真が透けるよう、グリッドはウインドウ上端まで広げる。
        // 中身がツールバーに隠れないよう、余白は NSScrollView が自動で調整する。
        MediaGridView(files: store.files, thumbnails: store.thumbnails)
            .ignoresSafeArea()
            .overlay(alignment: .bottom) {
                if let error = store.error {
                    ErrorBanner(message: error).padding()
                }
            }
            .navigationTitle(store.kind.title)
            .navigationSubtitle(subtitle)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Media Type", selection: $store.kind) {
                        ForEach(MediaKind.allCases) { kind in
                            Text(kind.title).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()   // ラベルの文字に合わせた幅にする
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Refresh", systemImage: "arrow.clockwise", action: store.refresh)
                        .help("Reload the device and file list")
                }
            }
            // Finder からのドロップイン → adb push
            .dropDestination(for: URL.self) { urls, _ in
                let fileURLs = urls.filter(\.isFileURL)
                guard store.serial != nil, !fileURLs.isEmpty else { return false }
                store.push(fileURLs)
                return true
            }
    }

    private var subtitle: String {
        guard let serial = store.serial else { return "No device connected" }
        return "\(serial) · \(store.files.count) items"
    }
}

/// 画面下部に浮かべるエラー表示。macOS 26 以降は Liquid Glass、それ以前はマテリアルで描く。
private struct ErrorBanner: View {
    let message: String

    var body: some View {
        let content = Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.callout)
            .foregroundStyle(.red)
            .textSelection(.enabled)
            .lineLimit(3)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

        if #available(macOS 26, *) {
            content.glassEffect(.regular, in: .rect(cornerRadius: 14))
        } else {
            content.background(.regularMaterial, in: .rect(cornerRadius: 14))
        }
    }
}

#Preview {
    ContentView()
}
