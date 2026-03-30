import SwiftUI
import SwiftData

@main
struct DeutschLernerApp: App {
    @State private var languageSettings = LanguageSettings()
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([SavedWord.self, SavedArticle.self])

        do {
            modelContainer = try ModelContainer(for: schema)
        } catch {
            print("ModelContainer failed: \(error). Deleting old store...")

            // Find and delete ALL SwiftData stores in Application Support
            let fileManager = FileManager.default
            if let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                let candidates = [
                    appSupport.appendingPathComponent("default.store"),
                    appSupport.appendingPathComponent("LinguaLens.store"),
                ]
                for base in candidates {
                    for suffix in ["", "-shm", "-wal"] {
                        let fileURL = URL(fileURLWithPath: base.path() + suffix)
                        try? fileManager.removeItem(at: fileURL)
                    }
                }
            }

            do {
                modelContainer = try ModelContainer(for: schema)
            } catch {
                fatalError("Could not create ModelContainer after reset: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                TextInputView()
                    .tabItem {
                        Label("Translate", systemImage: "text.book.closed")
                    }
                ArticleListView()
                    .tabItem {
                        Label("Articles", systemImage: "doc.text")
                    }
                WordListView()
                    .tabItem {
                        Label("Words", systemImage: "list.star")
                    }
            }
            .environment(languageSettings)
        }
        .modelContainer(modelContainer)
    }
}
