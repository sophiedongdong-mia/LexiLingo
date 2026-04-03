import SwiftUI
import SwiftData
import Translation

enum WordSortOption: String, CaseIterable, Identifiable {
    case dateNewest = "Newest First"
    case dateOldest = "Oldest First"
    case alphabetical = "A → Z"
    case alphabeticalReverse = "Z → A"
    case ratingHigh = "Rating: High → Low"
    case ratingLow = "Rating: Low → High"

    var id: String { rawValue }
}

enum WordFilterStar: Int, CaseIterable, Identifiable {
    case all = -1
    case unrated = 0
    case one = 1, two = 2, three = 3, four = 4, five = 5

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .all: "All"
        case .unrated: "Unrated"
        case .one: "1+"
        case .two: "2+"
        case .three: "3+"
        case .four: "4+"
        case .five: "5"
        }
    }
}

enum WordFilterType: String, CaseIterable, Identifiable {
    case all = "All"
    case nouns = "Nouns"
    case verbs = "Verbs"
    case other = "Other"

    var id: String { rawValue }
}

struct WordListView: View {
    @Query(sort: \SavedWord.dateAdded, order: .reverse) private var words: [SavedWord]
    @Environment(\.modelContext) private var modelContext
    @State private var quizMode = false
    @State private var articleLookupConfig: TranslationSession.Configuration?
    @State private var wordsNeedingArticles: [SavedWord] = []
    @State private var searchText = ""
    @State private var sortOption: WordSortOption = .dateNewest
    @State private var starFilter: WordFilterStar = .all
    @State private var typeFilter: WordFilterType = .all
    @State private var showFilters = false

    private var filteredAndSorted: [SavedWord] {
        var result = words

        // Search
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.sourceWord.lowercased().contains(query) ||
                $0.translatedWord.lowercased().contains(query) ||
                $0.displayForm.lowercased().contains(query)
            }
        }

        // Star filter
        switch starFilter {
        case .all: break
        case .unrated: result = result.filter { $0.rating == 0 }
        default: result = result.filter { $0.rating >= starFilter.rawValue }
        }

        // Type filter
        switch typeFilter {
        case .all: break
        case .nouns: result = result.filter { $0.isNoun }
        case .verbs: result = result.filter { $0.isVerb }
        case .other: result = result.filter { !$0.isNoun && !$0.isVerb }
        }

        // Sort
        switch sortOption {
        case .dateNewest:
            result.sort { $0.dateAdded > $1.dateAdded }
        case .dateOldest:
            result.sort { $0.dateAdded < $1.dateAdded }
        case .alphabetical:
            result.sort { $0.displayForm.lowercased() < $1.displayForm.lowercased() }
        case .alphabeticalReverse:
            result.sort { $0.displayForm.lowercased() > $1.displayForm.lowercased() }
        case .ratingHigh:
            result.sort { $0.rating > $1.rating }
        case .ratingLow:
            result.sort { $0.rating < $1.rating }
        }

        return result
    }

    private var hasActiveFilters: Bool {
        starFilter != .all || typeFilter != .all || sortOption != .dateNewest
    }

    var body: some View {
        NavigationStack {
            Group {
                if words.isEmpty {
                    ContentUnavailableView(
                        "No Saved Words",
                        systemImage: "text.book.closed",
                        description: Text("Tap words in translated text to save them here.")
                    )
                    .foregroundStyle(Theme.textSecondary)
                } else {
                    VStack(spacing: 0) {
                        // Filter bar
                        if showFilters {
                            filterBar
                        }

                        List {
                            Section {
                                NavigationLink {
                                    FlashCardPickerView()
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: "rectangle.on.rectangle.angled")
                                            .font(.title2)
                                            .foregroundStyle(Theme.accent)
                                            .frame(width: 36)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Flashcards")
                                                .font(.headline)
                                                .foregroundStyle(Theme.textPrimary)
                                            Text("\(words.count) words available")
                                                .font(.caption)
                                                .foregroundStyle(Theme.textSecondary)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                                .listRowBackground(Theme.bgCard)
                            }

                            Section {
                                if filteredAndSorted.isEmpty {
                                    HStack {
                                        Spacer()
                                        VStack(spacing: 8) {
                                            Image(systemName: "magnifyingglass")
                                                .font(.title2)
                                                .foregroundStyle(Theme.textTertiary)
                                            Text("No words match filters")
                                                .font(.callout)
                                                .foregroundStyle(Theme.textSecondary)
                                            Button("Clear Filters") {
                                                resetFilters()
                                            }
                                            .font(.caption)
                                            .foregroundStyle(Theme.accent)
                                        }
                                        .padding(.vertical, 20)
                                        Spacer()
                                    }
                                    .listRowBackground(Theme.bgSecondary)
                                } else {
                                    ForEach(filteredAndSorted) { word in
                                        NavigationLink(value: word) {
                                            WordRow(word: word, quizMode: quizMode)
                                        }
                                        .listRowBackground(Theme.bgSecondary)
                                    }
                                    .onDelete(perform: deleteFilteredWords)
                                }
                            } header: {
                                HStack {
                                    Text("Saved Words")
                                    Spacer()
                                    Text("\(filteredAndSorted.count) of \(words.count)")
                                        .font(.caption2)
                                        .foregroundStyle(Theme.textTertiary)
                                }
                            }
                        }
                        .scrollContentBackground(.hidden)
                        .background(Theme.bg)
                    }
                }
            }
            .background(Theme.bg)
            .navigationTitle("Word List")
            .searchable(text: $searchText, prompt: "Search words...")
            .navigationDestination(for: SavedWord.self) { word in
                WordDetailView(word: word)
            }
            .toolbar {
                if !words.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        HStack(spacing: 12) {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    showFilters.toggle()
                                }
                            } label: {
                                Image(systemName: showFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                                    .foregroundStyle(hasActiveFilters ? Theme.accent : Theme.textSecondary)
                            }

                            Button(quizMode ? "Show All" : "Quiz Mode") {
                                quizMode.toggle()
                            }
                            .foregroundStyle(Theme.accent)
                        }
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                        .opacity(words.isEmpty ? 0 : 1)
                        .foregroundStyle(Theme.accent)
                }
            }
            .onAppear {
                lookUpMissingArticles()
            }
            .translationTask(articleLookupConfig) { session in
                await fetchArticles(session: session)
            }
        }
    }

    private var filterBar: some View {
        VStack(spacing: 10) {
            // Sort
            HStack {
                Text("Sort")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 40, alignment: .leading)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(WordSortOption.allCases) { option in
                            FilterChip(
                                label: option.rawValue,
                                isSelected: sortOption == option
                            ) {
                                sortOption = option
                            }
                        }
                    }
                }
            }

            // Star filter
            HStack {
                Text("Stars")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 40, alignment: .leading)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(WordFilterStar.allCases) { filter in
                            FilterChip(
                                label: filter.label,
                                isSelected: starFilter == filter,
                                icon: filter.rawValue > 0 ? "star.fill" : nil,
                                iconColor: Theme.warning
                            ) {
                                starFilter = filter
                            }
                        }
                    }
                }
            }

            // Type filter
            HStack {
                Text("Type")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 40, alignment: .leading)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(WordFilterType.allCases) { filter in
                            FilterChip(
                                label: filter.rawValue,
                                isSelected: typeFilter == filter
                            ) {
                                typeFilter = filter
                            }
                        }
                    }
                }
            }

            if hasActiveFilters {
                Button {
                    resetFilters()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.caption2)
                        Text("Clear All Filters")
                            .font(.caption)
                    }
                    .foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Theme.bgSecondary)
    }

    private func resetFilters() {
        sortOption = .dateNewest
        starFilter = .all
        typeFilter = .all
    }

    private func deleteFilteredWords(at offsets: IndexSet) {
        let filtered = filteredAndSorted
        for index in offsets {
            modelContext.delete(filtered[index])
        }
    }

    private func lookUpMissingArticles() {
        wordsNeedingArticles = words.filter {
            $0.sourceLanguage == "de" && $0.isNoun && $0.article == nil
        }
        guard !wordsNeedingArticles.isEmpty else { return }

        articleLookupConfig = .init(
            source: Locale.Language(identifier: "en"),
            target: Locale.Language(identifier: "de")
        )
    }

    private func fetchArticles(session: TranslationSession) async {
        let batch = wordsNeedingArticles
        guard !batch.isEmpty else { return }

        do {
            let requests = batch.enumerated().map { index, word in
                TranslationSession.Request(
                    sourceText: "the \(word.translatedWord)",
                    clientIdentifier: "\(index)"
                )
            }

            let responses = try await session.translations(from: requests)
            for response in responses {
                guard let idStr = response.clientIdentifier,
                      let index = Int(idStr),
                      index < batch.count else { continue }

                let word = batch[index]
                let translated = response.targetText.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)

                let germanArticles = ["der", "die", "das"]
                for art in germanArticles {
                    if translated.hasPrefix(art + " ") {
                        word.article = art
                        break
                    }
                }
            }
            try? modelContext.save()
        } catch {
            print("[VocabLens] Article lookup failed: \(error)")
        }
    }
}

// MARK: - Filter Chip

private struct FilterChip: View {
    let label: String
    let isSelected: Bool
    var icon: String? = nil
    var iconColor: Color = Theme.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 3) {
                if let icon, isSelected {
                    Image(systemName: icon)
                        .font(.system(size: 8))
                        .foregroundStyle(iconColor)
                }
                Text(label)
                    .font(.caption2.weight(.medium))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? Theme.accent : Theme.bgTertiary)
            .foregroundStyle(isSelected ? .white : Theme.textPrimary)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(isSelected ? Theme.accent : Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Word Row

private struct WordRow: View {
    let word: SavedWord
    let quizMode: Bool
    @State private var revealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                if let lang = word.sourceLang {
                    Text(lang.flag)
                }

                Text(word.displayForm)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
            }

            HStack(spacing: 4) {
                if let label = word.formLabel {
                    Text(label)
                        .font(.caption2)
                        .foregroundStyle(Theme.accent)
                        .italic()
                }
                if word.rating > 0 {
                    StarRatingLabel(rating: word.rating, size: 8)
                }
            }

            if quizMode && !revealed {
                Button("Tap to reveal") {
                    revealed = true
                }
                .font(.subheadline)
                .foregroundStyle(Theme.accent)
            } else {
                HStack(spacing: 6) {
                    if let lang = word.targetLang {
                        Text(lang.flag)
                    }
                    Text(word.translatedWord)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .padding(.vertical, 2)
        .onChange(of: quizMode) {
            revealed = false
        }
    }
}
