import SwiftUI

@main
struct AndroidScreenshotsTransferApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // タイトルとサブタイトルを 2 段で出す、背の高い一体型ツールバー
        .windowToolbarStyle(.unified(showsTitle: true))
    }
}
