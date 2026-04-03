import SwiftUI
import SwiftData
import Translation

struct TextInputView: View {
    @Environment(LanguageSettings.self) private var settings
    @Environment(StoreManager.self) private var storeManager
    @Environment(\.modelContext) private var modelContext
    @Query private var savedWords: [SavedWord]
    @State private var viewModel = TextTranslationViewModel()
    @State private var showResults = false
    @State private var showSettings = false
    @State private var articleSaved = false
    @State private var showDownloadSheet = false
    @State private var showUpgrade = false
    @State private var articleTitle = ""
    private let tracker = TranslationTracker()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if showResults && !viewModel.sentencePairs.isEmpty {
                    resultView
                } else {
                    inputView
                }
            }
            .background(Theme.bg)
            .navigationTitle("VocabLens")
            .toolbar {
                if showResults {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Back") {
                            showResults = false
                        }
                        .foregroundStyle(Theme.accent)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gear")
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
            .translationTask(viewModel.translationConfiguration) { session in
                await viewModel.performBatchTranslation(using: session)
            }
            .task {
                await viewModel.checkAvailability(settings: settings)
            }
            .onChange(of: settings.sourceLanguage) {
                showResults = false
                viewModel.sentencePairs = []
                viewModel.translationConfiguration = nil
                articleSaved = false
                Task { await viewModel.checkAvailability(settings: settings) }
            }
            .onChange(of: settings.targetLanguage) {
                showResults = false
                viewModel.sentencePairs = []
                viewModel.translationConfiguration = nil
                articleSaved = false
                Task { await viewModel.checkAvailability(settings: settings) }
            }
            .onChange(of: viewModel.isTranslating) { oldValue, newValue in
                if oldValue == true && newValue == false && !articleSaved {
                    saveArticle()
                }
            }
            .sheet(isPresented: $showSettings) {
                LanguageSettingsView()
            }
            .sheet(isPresented: $showDownloadSheet) {
                LanguageDownloadView(
                    source: settings.sourceLocale,
                    target: settings.targetLocale,
                    sourceLabel: settings.sourceLanguage.displayName,
                    targetLabel: settings.targetLanguage.displayName
                )
            }
        }
    }

    private var inputView: some View {
        VStack(spacing: 16) {
            Button {
                showSettings = true
            } label: {
                HStack {
                    Text(settings.languagePairLabel)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.textPrimary)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Theme.bgTertiary)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .padding(.top, 8)

            if let available = viewModel.languageAvailable {
                HStack {
                    Image(systemName: available ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(available ? Theme.success : Theme.warning)
                    Text(available ? "\(settings.sourceLanguage.displayName) → \(settings.targetLanguage.displayName) ready" : "Translation unavailable")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()

                    Button {
                        showDownloadSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down.circle")
                            Text("Download Pack")
                        }
                        .font(.caption)
                        .foregroundStyle(Theme.accent)
                    }
                }
                .padding(.horizontal)
            }

            // Article title field
            TextField("Article title (optional)", text: $articleTitle)
                .font(.callout)
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Theme.bgTertiary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border, lineWidth: 1))
                .padding(.horizontal)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $viewModel.inputText)
                    .font(.body)
                    .foregroundStyle(Theme.textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(4)

                if viewModel.inputText.isEmpty {
                    Text("Paste \(settings.sourceLanguage.displayName) text here...")
                        .foregroundStyle(Theme.textTertiary)
                        .padding(8)
                        .allowsHitTesting(false)
                }
            }
            .frame(minHeight: 180)
            .background(Theme.bgTertiary)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
            .padding(.horizontal)

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Theme.danger)
                    .padding(.horizontal)
            }

            HStack(spacing: 12) {
                Button {
                    viewModel.inputText = ""
                    articleTitle = ""
                    articleSaved = false
                } label: {
                    Text("Clear")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(Theme.textSecondary)
                .controlSize(.large)
                .disabled(viewModel.inputText.isEmpty)

                Button {
                    if tracker.canTranslate(isPro: storeManager.isPro) {
                        articleSaved = false
                        tracker.incrementCount()
                        viewModel.startTranslation(settings: settings)
                        showResults = true
                    } else {
                        showUpgrade = true
                    }
                } label: {
                    if viewModel.isTranslating {
                        ProgressView()
                            .tint(Theme.textPrimary)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Translate")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .controlSize(.large)
                .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isTranslating)
            }
            .padding(.horizontal)

            if !storeManager.isPro {
                let remaining = tracker.remainingToday(isPro: false)
                Text("\(remaining) of \(ProConstants.freeTranslationsPerDay) free translations remaining today")
                    .font(.caption)
                    .foregroundStyle(remaining > 0 ? Theme.textTertiary : Theme.danger)
                    .padding(.horizontal)
            }

            Spacer().frame(height: 16)
        }
        .sheet(isPresented: $showUpgrade) {
            UpgradePromptView(feature: "You've used all 3 free translations today. Upgrade for unlimited translations.")
                .presentationDetents([.large])
        }
    }

    private var resultView: some View {
        SentenceListView(sentencePairs: viewModel.sentencePairs)
    }

    private func saveArticle() {
        let pairs = viewModel.sentencePairs
        guard !pairs.isEmpty else { return }
        guard pairs.contains(where: { !$0.translated.isEmpty }) else { return }

        let sourceText = pairs.map(\.source).joined(separator: "\n")
        let translatedText = pairs.map(\.translated).joined(separator: "\n")

        let allTextLower = sourceText.lowercased()
        let highlighted = savedWords
            .filter { allTextLower.contains($0.sourceWord.lowercased()) }
            .map(\.sourceWord)

        let article = SavedArticle(
            sourceText: sourceText,
            translatedText: translatedText,
            sourceLanguage: settings.sourceLanguage.rawValue,
            targetLanguage: settings.targetLanguage.rawValue,
            title: articleTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : articleTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            highlightedWords: highlighted
        )
        modelContext.insert(article)
        do {
            try modelContext.save()
            articleSaved = true
        } catch {
            print("[LinguaLens] Article save failed: \(error)")
        }
    }
}

struct LanguageDownloadView: View {
    let source: Locale.Language
    let target: Locale.Language
    let sourceLabel: String
    let targetLabel: String

    @Environment(\.dismiss) private var dismiss
    @State private var config: TranslationSession.Configuration?
    @State private var status: String = "Checking language pack..."
    @State private var isDone = false

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.textSecondary)
                        .font(.title3)
                }
            }

            Image(systemName: "arrow.down.circle")
                .font(.system(size: 48))
                .foregroundStyle(Theme.accent)

            Text("\(sourceLabel) → \(targetLabel)")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)

            if isDone {
                Label(status, systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Theme.success)
            } else {
                HStack {
                    ProgressView()
                        .controlSize(.small)
                        .tint(Theme.accent)
                    Text(status)
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            if isDone {
                Button("Done") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
            }

            Spacer()
        }
        .padding()
        .background(Theme.bg)
        .presentationDetents([.fraction(0.4)])
        .onAppear {
            config = .init(source: source, target: target)
        }
        .translationTask(config) { session in
            status = "Downloading language pack..."
            do {
                let response = try await session.translate("hello")
                status = "Language pack ready! (\(response.targetText))"
            } catch {
                status = "Download may have been cancelled or failed."
            }
            isDone = true
        }
    }
}
