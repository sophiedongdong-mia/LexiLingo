import SwiftUI
import SwiftData

@main
struct DeutschLernerApp: App {
    @State private var languageSettings = LanguageSettings()
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([SavedWord.self, SavedArticle.self])
        let config = ModelConfiguration("LinguaLens", isStoredInMemoryOnly: false)

        do {
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Schema changed — delete old store and retry
            print("ModelContainer failed: \(error). Recreating store...")
            let url = config.url
            let fileManager = FileManager.default
            // Remove all SQLite files
            for suffix in ["", "-shm", "-wal"] {
                let fileURL = URL(fileURLWithPath: url.path() + suffix)
                try? fileManager.removeItem(at: fileURL)
            }
            do {
                modelContainer = try ModelContainer(for: schema, configurations: [config])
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
