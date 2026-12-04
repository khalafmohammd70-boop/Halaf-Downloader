import SwiftUI
import AVKit
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var library: MediaLibrary
    @EnvironmentObject private var downloads: DownloadManager
    @AppStorage("appLanguage") private var appLanguage = "ar"
    @State private var selectedTab = 0
    @State private var link = ""
    @State private var showImporter = false
    @State private var showSettings = false
    @State private var alertText = ""
    @State private var showAlert = false
    @State private var playingURL: URL?

    private var isArabic: Bool { appLanguage == "ar" }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.055, blue: 0.10).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    switch selectedTab {
                    case 0: home
                    case 1: libraryView
                    default: downloadsView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                bottomBar
            }
        }
        .environment(\.layoutDirection, isArabic ? .rightToLeft : .leftToRight)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSettings) {
            SettingsView(language: $appLanguage)
        }
        .sheet(item: $playingURL) { url in
            VideoPlayer(player: AVPlayer(url: url))
                .ignoresSafeArea()
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.movie, .audio, .mp3, .mpeg4Movie, .mpeg4Audio], allowsMultipleSelection: true) { result in
            if case .success(let urls) = result {
                for url in urls {
                    let access = url.startAccessingSecurityScopedResource()
                    let destination = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                        .appendingPathComponent(url.lastPathComponent)
                    do {
                        if FileManager.default.fileExists(atPath: destination.path) {
                            try FileManager.default.removeItem(at: destination)
                        }
                        try FileManager.default.copyItem(at: url, to: destination)
                        library.add(url: destination, title: url.lastPathComponent,
                                    isAudio: ["mp3","m4a","aac","wav","flac"].contains(url.pathExtension.lowercased()))
                    } catch { }
                    if access { url.stopAccessingSecurityScopedResource() }
                }
            }
        }
        .alert(isArabic ? "تنبيه" : "Notice", isPresented: $showAlert) {
            Button(isArabic ? "حسناً" : "OK", role: .cancel) { }
        } message: { Text(alertText) }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("HALAF").font(.system(size: 25, weight: .black, design: .rounded)).tracking(2)
                    .foregroundStyle(.white)
                Text("DOWNLOADER").font(.system(size: 10, weight: .bold)).tracking(3)
                    .foregroundStyle(Color.cyan)
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(Color.white.opacity(0.09), in: Circle())
            }
        }
        .padding(.horizontal, 22).padding(.top, 12).padding(.bottom, 20)
    }

    private var home: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(isArabic ? "كل وسائطك في مكان واحد" : "All your media in one place")
                        .font(.system(size: 25, weight: .bold))
                        .foregroundStyle(.white)
                    Text(isArabic ? "احفظ الملفات التي تملك حق تنزيلها وشغّلها بسهولة." : "Save media you are authorized to download and play it easily.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.65))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Label(isArabic ? "رابط ملف مباشر" : "Direct file URL", systemImage: "link")
                        .font(.headline).foregroundStyle(.white)
                    TextField("https://example.com/video.mp4", text: $link)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL).autocorrectionDisabled()
                        .padding(15)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                    Button {
                        Task {
                            await downloads.download(from: link, library: library)
                            alertText = localizedStatus(downloads.status)
                            showAlert = !downloads.status.isEmpty
                            link = ""
                        }
                    } label: {
                        HStack {
                            if downloads.isDownloading { ProgressView().tint(.white) }
                            Image(systemName: "arrow.down.circle.fill")
                            Text(isArabic ? "تنزيل الملف" : "Download file").fontWeight(.bold)
                        }
                        .frame(maxWidth: .infinity).padding(15)
                        .background(LinearGradient(colors: [Color.cyan, Color.blue], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                    }
                    .disabled(downloads.isDownloading || link.isEmpty)
                    Text(isArabic ? "يدعم الروابط المباشرة للملفات فقط، ولا يستخرج الفيديوهات من YouTube." : "Supports direct file links only; it does not extract videos from YouTube.")
                        .font(.caption2).foregroundStyle(.white.opacity(0.48))
                }
                .padding(18)
                .background(Color(red: 0.07, green: 0.12, blue: 0.21), in: RoundedRectangle(cornerRadius: 22))
                HStack(spacing: 12) {
                    featureCard(icon: "film", title: isArabic ? "فيديو" : "Video", detail: "MP4 • MOV")
                    featureCard(icon: "music.note", title: isArabic ? "صوت" : "Audio", detail: "MP3 • M4A")
                }
                Button { showImporter = true } label: {
                    Label(isArabic ? "استيراد ملفات من iPhone" : "Import files from iPhone", systemImage: "folder.badge.plus")
                        .fontWeight(.semibold).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding(16)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 24)
        }
    }

    private func featureCard(icon: String, title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).font(.title2).foregroundStyle(.cyan)
            Text(title).font(.headline).foregroundStyle(.white)
            Text(detail).font(.caption).foregroundStyle(.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 17))
    }

    private var libraryView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(isArabic ? "مكتبتي" : "My Library").font(.title2.bold()).foregroundStyle(.white).padding(.horizontal, 20)
            if library.items.isEmpty {
                emptyState(icon: "square.stack", text: isArabic ? "لا توجد ملفات بعد" : "No files yet")
            } else {
                List {
                    ForEach(library.items) { item in
                        HStack(spacing: 13) {
                            Image(systemName: item.isAudio ? "music.note" : "play.rectangle.fill")
                                .font(.title2).foregroundStyle(.cyan).frame(width: 38)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title).foregroundStyle(.white).lineLimit(1)
                                Text(item.isAudio ? "AUDIO" : "VIDEO").font(.caption2).foregroundStyle(.white.opacity(0.45))
                            }
                            Spacer()
                            Button { playingURL = library.fileURL(for: item) } label: {
                                Image(systemName: "play.fill").foregroundStyle(.cyan).padding(8)
                            }
                            Button(role: .destructive) { library.delete(item) } label: {
                                Image(systemName: "trash").foregroundStyle(.red).padding(8)
                            }
                        }
                        .listRowBackground(Color.white.opacity(0.05))
                    }
                }.scrollContentBackground(.hidden)
            }
        }.padding(.top, 8)
    }

    private var downloadsView: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(isArabic ? "التنزيلات" : "Downloads").font(.title2.bold()).foregroundStyle(.white)
            if downloads.isDownloading {
                ProgressView(value: downloads.progress)
                Text(isArabic ? "جارٍ التنزيل..." : "Downloading...")
                    .foregroundStyle(.white.opacity(0.7))
            } else {
                emptyState(icon: "arrow.down.circle", text: isArabic ? "لا توجد تنزيلات نشطة" : "No active downloads")
            }
            Spacer()
        }.padding(22)
    }

    private func emptyState(icon: String, text: String) -> some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: icon).font(.system(size: 42)).foregroundStyle(.cyan.opacity(0.7))
            Text(text).foregroundStyle(.white.opacity(0.55))
            Spacer()
        }.frame(maxWidth: .infinity)
    }

    private var bottomBar: some View {
        HStack {
            tabButton(0, icon: "house.fill", title: isArabic ? "الرئيسية" : "Home")
            tabButton(1, icon: "play.rectangle.on.rectangle", title: isArabic ? "المكتبة" : "Library")
            tabButton(2, icon: "arrow.down.circle", title: isArabic ? "التنزيلات" : "Downloads")
        }
        .padding(.top, 12).padding(.bottom, 8)
        .background(Color.black.opacity(0.35))
    }

    private func tabButton(_ index: Int, icon: String, title: String) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 18, weight: .semibold))
                Text(title).font(.caption2)
            }
            .foregroundStyle(selectedTab == index ? Color.cyan : Color.white.opacity(0.48))
            .frame(maxWidth: .infinity)
        }
    }

    private func localizedStatus(_ status: String) -> String {
        switch status {
        case "invalidURL": return isArabic ? "الرابط غير صالح. أدخل رابط ملف مباشر." : "Invalid URL. Enter a direct file URL."
        case "connecting": return isArabic ? "بدأ الاتصال." : "Connection started."
        case "downloadComplete": return isArabic ? "اكتمل التنزيل وأضيف الملف إلى المكتبة." : "Download complete. File added to your library."
        default: return isArabic ? "تعذر تنزيل الملف. تحقق من الرابط والاتصال." : "Download failed. Check the URL and connection."
        }
    }
}

struct SettingsView: View {
    @Binding var language: String
    @Environment(\.dismiss) private var dismiss
    private var ar: Bool { language == "ar" }

    var body: some View {
        NavigationStack {
            Form {
                Section(ar ? "اللغة" : "Language") {
                    Picker(ar ? "لغة التطبيق" : "App language", selection: $language) {
                        Text("العربية").tag("ar")
                        Text("English").tag("en")
                    }.pickerStyle(.segmented)
                }
                Section(ar ? "حول التطبيق" : "About") {
                    LabeledContent(ar ? "الاسم" : "Name", value: "Halaf Downloader")
                    LabeledContent(ar ? "الإصدار" : "Version", value: "0.1.0")
                }
                Section {
                    Text(ar ? "نزّل فقط الملفات التي تملكها أو لديك إذن بتنزيلها. لا يدعم التطبيق استخراج المحتوى من YouTube." : "Only download files you own or are authorized to download. YouTube content extraction is not supported.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(ar ? "الإعدادات" : "Settings")
            .toolbar { ToolbarItem(placement: .confirmationAction) {
                Button(ar ? "تم" : "Done") { dismiss() }
            }}
        }
        .preferredColorScheme(.dark)
    }
}

extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}
