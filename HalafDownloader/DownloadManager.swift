import Foundation

@MainActor
final class DownloadManager: ObservableObject {
    @Published var progress: Double = 0
    @Published var isDownloading = false
    @Published var status = ""
    @Published var lastDownloadedURL: URL?

    func download(from string: String, library: MediaLibrary) async {
        guard let remoteURL = URL(string: string),
              ["https", "http"].contains(remoteURL.scheme?.lowercased() ?? ""),
              remoteURL.host != nil else {
            status = "invalidURL"
            return
        }

        isDownloading = true
        progress = 0
        status = "connecting"

        defer { isDownloading = false }

        do {
            let (temporaryURL, response) = try await URLSession.shared.download(from: remoteURL)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                status = "downloadFailed"
                return
            }

            let suggested = response.suggestedFilename ?? remoteURL.lastPathComponent
            let safeName = suggested.isEmpty ? "media-\(UUID().uuidString)" : suggested
            let destination = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent(safeName)

            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.moveItem(at: temporaryURL, to: destination)

            let ext = destination.pathExtension.lowercased()
            let audioExtensions = ["mp3", "m4a", "aac", "wav", "flac"]
            library.add(url: destination, title: safeName,
                        isAudio: audioExtensions.contains(ext))
            lastDownloadedURL = destination
            progress = 1
            status = "downloadComplete"
        } catch {
            status = "downloadFailed"
        }
    }
}
