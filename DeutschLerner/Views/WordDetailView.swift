import SwiftUI
import SwiftData
import Translation

struct WordDetailView: View {
    let word: SavedWord

    @Environment(LanguageSettings.self) private var settings

    @State private var selectedDictionary: DictionarySource = .dictCC

    private var availableDictionaries: [DictionarySource] {
        guard let src = word.sourceLang, let tgt = word.targetLang else {
            return DictionarySource.allCases
        }
        return DictionarySource.allCases.filter { $0.supports(from: src, to: tgt) }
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
                    }

                    HStack {
                        if let lang = word.targetLang {
                            Text(lang.flag)
                                .font(.body)
                        }
                        Text(word.translatedWord)
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Context sentence
                if let context = word.contextSentence, !context.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Source Sentence", systemImage: "quote.opening")
                            .font(.headline)

                        Text(context)
                            .font(.body)
                            .italic()
                            .foregroundStyle(.secondary)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }

                // Date added
                VStack(alignment: .leading, spacing: 8) {
                    Label("Date Added", systemImage: "calendar")
                        .font(.headline)

                    Text(word.dateAdded, format: .dateTime.day().month(.wide).year().hour().minute())
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                // Dictionary section
                VStack(alignment: .leading, spacing: 8) {
                    Label("Dictionary Lookup", systemImage: "text.book.closed")
                        .font(.headline)

                    // Show recommended badge
                    if let src = word.sourceLang, let tgt = word.targetLang {
                        let recommended = DictionarySource.recommended(from: src, to: tgt)
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                                .font(.caption2)
                            Text("Recommended: \(recommended.rawValue)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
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
                                                ? Color.blue
                                                : Color(.systemGray5)
                                        )
                                        .foregroundStyle(selectedDictionary == dict ? .white : .primary)
                                        .clipShape(Capsule())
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
                                    .stroke(.quaternary, lineWidth: 1)
                            )
                    } else {
                        Text("Dictionary not available for this language pair")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .padding()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Word Detail")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Auto-select the best dictionary for this word's language pair
            if let src = word.sourceLang, let tgt = word.targetLang {
                selectedDictionary = DictionarySource.recommended(from: src, to: tgt)
            } else {
                selectedDictionary = settings.preferredDictionary
            }
        }
    }
}
