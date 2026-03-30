import SwiftUI
import SwiftData
import Translation

struct TextInputView: View {
    @Environment(LanguageSettings.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = TextTranslationViewModel()
    @State private var showResults = false
    @State private var showSettings = false
    @State private var articleSaved = false
    @State private var showDownloadSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if showResults && !viewModel.sentencePairs.isEmpty {
                    resultView
                } else {
                    inputView
                }
            }
            .navigationTitle("LinguaLens")
            .toolbar {
                if showResults {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Back") {
                            showResults = false
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gear")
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
                    Image(systemName: "chevron.right")
                        .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray5))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 8)

            if let available = viewModel.languageAvailable {
                HStack {
                    Image(systemName: available ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(available ? .green : .orange)
                    Text(available ? "\(settings.sourceLanguage.displayName) → \(settings.targetLanguage.displayName) ready" : "Translation unavailable")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()

                    Button {
                        showDownloadSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down.circle")
                            Text("Download Pack")
                        }
                        .font(.caption)
                        .foregroundStyle(.blue)
                    }
                }
                .padding(.horizontal)
            }

            ZStack(alignment: .topLeading) {
                TextEditor(text: $viewModel.inputText)
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .padding(4)

                if viewModel.inputText.isEmpty {
                    Text("Paste \(settings.sourceLanguage.displayName) text here...")
                        .foregroundStyle(.tertiary)
                        .padding(8)
                        .allowsHitTesting(false)
                }
            }
            .frame(minHeight: 200)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            HStack(spacing: 12) {
                Button {
                    viewModel.inputText = ""
                    articleSaved = false
                } label: {
                    Text("Clear")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(viewModel.inputText.isEmpty)

                Button {
                    articleSaved = false
                    viewModel.startTranslation(settings: settings)
                    showResults = true
                } label: {
                    if viewModel.isTranslating {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Translate")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isTranslating)
            }
            .padding(.horizontal)
            .padding(.bottom)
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

        let article = SavedArticle(
            sourceText: sourceText,
            translatedText: translatedText,
            sourceLanguage: settings.sourceLanguage.rawValue,
            targetLanguage: settings.targetLanguage.rawValue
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

// Separate view so it gets its own .translationTask — the system will
// show the language-pack download dialog if the pack isn't installed yet.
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
                        .foregroundStyle(.secondary)
                        .font(.title3)
                }
            }

            Image(systemName: "arrow.down.circle")
                .font(.system(size: 48))
                .foregroundStyle(.blue)

            Text("\(sourceLabel) → \(targetLabel)")
                .font(.title3.weight(.semibold))

            if isDone {
                Label(status, systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                HStack {
                    ProgressView()
                        .controlSize(.small)
                    Text(status)
                        .foregroundStyle(.secondary)
                }
            }

            if isDone {
                Button("Done") { dismiss() }
                    .buttonStyle(.borderedProminent)
            }

            Spacer()
        }
        .padding()
        .presentationDetents([.fraction(0.4)])
        .onAppear {
            config = .init(source: source, target: target)
        }
        .translationTask(config) { session in
            // Attempting a translation triggers the system download dialog
            // if the language pack is not installed.
            status = "Downloading language pack..."
            do {
                let response = try await session.translate("hello")
                // If we get here, the pack is installed (or was just downloaded)
                status = "Language pack ready! (\(response.targetText))"
            } catch {
                status = "Download may have been cancelled or failed."
            }
            isDone = true
        }
    }
}
