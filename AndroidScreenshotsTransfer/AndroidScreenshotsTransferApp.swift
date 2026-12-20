import SwiftUI

@main
struct AndroidScreenshotsTransferApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        // ウィンドウは 1 つだけ。Window 1 つだけの App はウィンドウを閉じると終了する
        Window("Android Screenshots Transfer", id: "main") {
            ContentView()
        }
        // タイトルとサブタイトルを 2 段で出す、背の高い一体型ツールバー
        .windowToolbarStyle(.unified(showsTitle: true))
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillTerminate(_ notification: Notification) {
        ADB.stopServerIfStartedByApp()
    }
}
