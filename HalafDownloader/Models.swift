import Foundation

struct MediaItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var fileName: String
    var isAudio: Bool

    init(title: String, fileName: String, isAudio: Bool) {
        self.id = UUID()
        self.title = title
        self.fileName = fileName
        self.isAudio = isAudio
    }
}

@MainActor
final class MediaLibrary: ObservableObject {
    @Published var items: [MediaItem] = []

    func add(url: URL, title: String, isAudio: Bool) {
        items.insert(MediaItem(title: title, fileName: url.lastPathComponent, isAudio: isAudio), at: 0)
    }

    func fileURL(for item: MediaItem) -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(item.fileName)
    }

    func delete(_ item: MediaItem) {
        try? FileManager.default.removeItem(at: fileURL(for: item))
        items.removeAll { $0.id == item.id }
    }
}
