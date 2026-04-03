import SwiftUI
import SwiftData
import Translation

struct WordDetailView: View {
    let word: SavedWord

    @Environment(LanguageSettings.self) private var settings
    @Environment(StoreManager.self) private var storeManager

    @State private var selectedDictionary: DictionarySource = .dictCC
    @State private var showUpgrade = false

    private var availableDictionaries: [DictionarySource] {
        guard let src = word.sourceLang, let tgt = word.targetLang else {
            return DictionarySource.allCases
        }
        let all = DictionarySource.allCases.filter { $0.supports(from: src, to: tgt) }
        if storeManager.isPro { return all }
        // Free: only Wiktionary + recommended
        let recommended = DictionarySource.recommended(from: src, to: tgt)
        return all.filter { $0 == .wiktionary || $0 == recommended }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Word header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        if let lang = word.sourceLang {
                            Text(lang.flag)
                                .font(.title2)
                        }
                        Text(word.sourceWord)
                            .font(.largeTitle.bold())
                            .foregroundStyle(Theme.textPrimary)
                    }

                    HStack {
                        if let lang = word.targetLang {
                            Text(lang.flag)
                                .font(.body)
                        }
                        Text(word.translatedWord)
                            .font(.title3)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Theme.bgCard)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))

                // Rating
                VStack(alignment: .leading, spacing: 8) {
                    Label("Rating", systemImage: "star")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)

                    if storeManager.isPro {
                        StarRatingView(rating: Bindable(word).rating, size: 28)
                    } else {
                        Button {
                            showUpgrade = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "lock.fill")
                                    .font(.caption)
                                Text("Upgrade to rate words")
                                    .font(.callout)
                            }
                            .foregroundStyle(Theme.textTertiary)
                        }
                    }
                }

                // Context sentence
                if let context = word.contextSentence, !context.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Source Sentence", systemImage: "quote.opening")
                            .font(.headline)
                            .foregroundStyle(Theme.textPrimary)

                        Text(context)
                            .font(.body)
                            .italic()
                            .foregroundStyle(Theme.textSecondary)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.bgCard)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border, lineWidth: 1))
                    }
                }

                // Date added
                VStack(alignment: .leading, spacing: 8) {
                    Label("Date Added", systemImage: "calendar")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)

                    Text(word.dateAdded, format: .dateTime.day().month(.wide).year().hour().minute())
                        .font(.body)
                        .foregroundStyle(Theme.textSecondary)
                }

                // Dictionary section
                VStack(alignment: .leading, spacing: 8) {
                    Label("Dictionary Lookup", systemImage: "text.book.closed")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)

                    if let src = word.sourceLang, let tgt = word.targetLang {
                        let recommended = DictionarySource.recommended(from: src, to: tgt)
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundStyle(Theme.warning)
                                .font(.caption2)
                            Text("Recommended: \(recommended.rawValue)")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(availableDictionaries) { dict in
                                Button {
                                    selectedDictionary = dict
                                } label: {
                                    Text(dict.rawValue)
                                        .font(.caption.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            selectedDictionary == dict
                                                ? Theme.accent
                                                : Theme.bgTertiary
                                        )
                                        .foregroundStyle(selectedDictionary == dict ? .white : Theme.textPrimary)
                                        .clipShape(Capsule())
                                        .overlay(
                                            Capsule().stroke(
                                                selectedDictionary == dict ? Theme.accent : Theme.border,
                                                lineWidth: 1
                                            )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if let sourceLang = word.sourceLang,
                       let targetLang = word.targetLang,
                       let url = selectedDictionary.url(for: word.sourceWord, from: sourceLang, to: targetLang) {
                        DictionaryWebView(url: url)
                            .frame(minHeight: 400)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Theme.border, lineWidth: 1)
                            )
                    } else {
                        Text("Dictionary not available for this language pair")
                            .font(.callout)
                            .foregroundStyle(Theme.textSecondary)
                            .padding()
                    }
                }
            }
            .padding()
        }
        .background(Theme.bg)
        .navigationTitle("Word Detail")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showUpgrade) {
            UpgradePromptView(feature: "Unlock star ratings, all 8 dictionaries, and more.")
                .presentationDetents([.large])
        }
        .onAppear {
            if let src = word.sourceLang, let tgt = word.targetLang {
                selectedDictionary = DictionarySource.recommended(from: src, to: tgt)
            } else {
                selectedDictionary = settings.preferredDictionary
            }
        }
    }
}
