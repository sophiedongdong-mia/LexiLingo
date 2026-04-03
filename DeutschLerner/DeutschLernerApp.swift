import SwiftUI
import SwiftData

@main
struct VocabLensApp: App {
    @State private var languageSettings = LanguageSettings()
    @State private var storeManager = StoreManager()
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([SavedWord.self, SavedArticle.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)

        do {
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            print("ModelContainer failed: \(error)")

            // Only delete store on first install or unrecoverable corruption
            // Check if this is likely a fresh install (no existing data to lose)
            let fileManager = FileManager.default
            var hasExistingStore = false
            if let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                if let contents = try? fileManager.contentsOfDirectory(at: appSupport, includingPropertiesForKeys: nil) {
                    for fileURL in contents {
                        if fileURL.lastPathComponent.hasSuffix(".store") {
                            let attributes = try? fileManager.attributesOfItem(atPath: fileURL.path())
                            let fileSize = attributes?[.size] as? Int ?? 0
                            // If store exists and has data (>4KB), this is NOT a fresh install
                            if fileSize > 4096 {
                                hasExistingStore = true
                            }
                        }
                    }

                    if !hasExistingStore {
                        // Safe to delete — no meaningful user data
                        for fileURL in contents where fileURL.lastPathComponent.contains(".store") {
                            try? fileManager.removeItem(at: fileURL)
                        }
                    }
                }
            }

            do {
                modelContainer = try ModelContainer(for: schema, configurations: [config])
            } catch {
                if hasExistingStore {
                    // Last resort: delete and recreate, but log prominently
                    print("WARNING: Deleting existing store due to unrecoverable migration failure")
                    if let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                        if let contents = try? fileManager.contentsOfDirectory(at: appSupport, includingPropertiesForKeys: nil) {
                            for fileURL in contents where fileURL.lastPathComponent.contains(".store") {
                                try? fileManager.removeItem(at: fileURL)
                            }
                        }
                    }
                }
                do {
                    modelContainer = try ModelContainer(for: schema, configurations: [config])
                } catch {
                    fatalError("Could not create ModelContainer: \(error)")
                }
            }
        }

        Self.applyUIKitAppearance()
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
            .tint(Theme.accent)
            .environment(languageSettings)
            .environment(storeManager)
            .preferredColorScheme(languageSettings.selectedTheme.colorScheme)
            .task {
                // Re-sync scheduled notifications on launch
                if languageSettings.remindersEnabled {
                    NotificationManager.shared.scheduleReminders(
                        enabled: true,
                        time: languageSettings.reminderTime,
                        frequency: languageSettings.reminderFrequency
                    )
                }
            }
            .onChange(of: languageSettings.selectedTheme) {
                Self.applyUIKitAppearance()
                // Force UIKit to pick up new appearances
                for scene in UIApplication.shared.connectedScenes {
                    if let windowScene = scene as? UIWindowScene {
                        for window in windowScene.windows {
                            let root = window.rootViewController
                            window.rootViewController = nil
                            window.rootViewController = root
                        }
                    }
                }
            }
        }
        .modelContainer(modelContainer)
    }

    static func applyUIKitAppearance() {
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(Theme.bg)
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor(Theme.textPrimary)]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor(Theme.textPrimary)]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor(Theme.bg)
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance

        UITableView.appearance().backgroundColor = UIColor(Theme.bg)
        UITableViewCell.appearance().backgroundColor = UIColor(Theme.bgSecondary)
    }
}
