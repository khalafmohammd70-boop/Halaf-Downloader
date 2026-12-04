import SwiftUI

@main
struct HalafDownloaderApp: App {
    @StateObject private var library = MediaLibrary()
    @StateObject private var downloads = DownloadManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(library)
                .environmentObject(downloads)
        }
    }
}
