import SwiftUI

struct ContentView: View {
    @StateObject private var store = DeviceStore()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(store.serial.map { "接続中: \($0)" } ?? "端末が見つかりません")
                Spacer()
                Picker("種類", selection: $store.kind) {
                    ForEach(MediaKind.allCases) { kind in
                        Text(kind.rawValue).tag(kind)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                Button("更新", action: store.refresh)
            }.padding()

            if let error = store.error {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(error)
                        .textSelection(.enabled)
                        .lineLimit(3)
                    Spacer(minLength: 0)
                }
                .font(.callout)
                .foregroundStyle(.red)
                .padding(.horizontal)
                .padding(.bottom, 8)
            }

            MediaGridView(files: store.files, thumbnails: store.thumbnails)
        }
        // Finder からのドロップイン → adb push
        .dropDestination(for: URL.self) { urls, _ in
            let fileURLs = urls.filter(\.isFileURL)
            guard store.serial != nil, !fileURLs.isEmpty else { return false }
            store.push(fileURLs)
            return true
        }
    }
}

#Preview {
    ContentView()
}
