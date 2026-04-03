import SwiftUI
import SwiftData

enum FlashCardPeriod: String, CaseIterable, Identifiable {
    case today = "Today"
    case yesterday = "Yesterday"
    case lastWeek = "Last 7 Days"
    case lastMonth = "Last 30 Days"
    case all = "All Words"

    var id: String { rawValue }

    var startDate: Date {
        let cal = Calendar.current
        let now = Date.now
        switch self {
        case .today:
            return cal.startOfDay(for: now)
        case .yesterday:
            return cal.startOfDay(for: cal.date(byAdding: .day, value: -1, to: now)!)
        case .lastWeek:
            return cal.startOfDay(for: cal.date(byAdding: .day, value: -7, to: now)!)
        case .lastMonth:
            return cal.startOfDay(for: cal.date(byAdding: .day, value: -30, to: now)!)
        case .all:
            return .distantPast
        }
    }
}

enum StarFilter: Identifiable, Hashable {
    case all
    case unrated
    case stars(Int)

    var id: String {
        switch self {
        case .all: "all"
        case .unrated: "unrated"
        case .stars(let n): "stars-\(n)"
        }
    }

    var label: String {
        switch self {
        case .all: "All Ratings"
        case .unrated: "Unrated"
        case .stars(let n): "\(n) Star\(n == 1 ? "" : "s")"
        }
    }

    static var allOptions: [StarFilter] {
        [.all, .unrated, .stars(1), .stars(2), .stars(3), .stars(4), .stars(5)]
    }

    func matches(_ word: SavedWord) -> Bool {
        switch self {
        case .all: true
        case .unrated: word.rating == 0
        case .stars(let n): word.rating == n
        }
    }
}

struct FlashCardPickerView: View {
    @Query(sort: \SavedWord.dateAdded, order: .reverse) private var allWords: [SavedWord]
    @Environment(StoreManager.self) private var storeManager
    @State private var selectedPeriod: FlashCardPeriod = .lastWeek
    @State private var selectedStarFilter: StarFilter = .all
    @State private var startSession = false

    private var filteredWords: [SavedWord] {
        allWords
            .filter { $0.dateAdded >= selectedPeriod.startDate }
            .filter { selectedStarFilter.matches($0) }
    }

    private var sessionWords: [SavedWord] {
        if storeManager.isPro {
            return filteredWords
        }
        return Array(filteredWords.prefix(ProConstants.freeFlashcardsPerSession))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "rectangle.on.rectangle.angled")
                    .font(.system(size: 56))
                    .foregroundStyle(Theme.accent)
                    .padding(.top, 24)

                Text("Flashcards")
                    .font(.title.bold())
                    .foregroundStyle(Theme.textPrimary)

                Text("Choose filters to review words you've saved.")
                    .font(.callout)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                // Time period filter
                VStack(alignment: .leading, spacing: 0) {
                    Text("Time Period")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal)
                        .padding(.bottom, 6)

                    VStack(spacing: 0) {
                        ForEach(FlashCardPeriod.allCases) { period in
                            let count = allWords.filter { $0.dateAdded >= period.startDate }.count
                            Button {
                                selectedPeriod = period
                            } label: {
                                HStack {
                                    Image(systemName: selectedPeriod == period ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(selectedPeriod == period ? Theme.accent : Theme.textTertiary)

                                    Text(period.rawValue)
                                        .foregroundStyle(Theme.textPrimary)

                                    Spacer()

                                    Text("\(count)")
                                        .font(.caption)
                                        .foregroundStyle(Theme.textSecondary)
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 10)
                            }
                            .buttonStyle(.plain)

                            if period != FlashCardPeriod.allCases.last {
                                Divider()
                                    .overlay(Theme.separator)
                                    .padding(.leading)
                            }
                        }
                    }
                    .background(Theme.bgCard)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
                }
                .padding(.horizontal)

                // Star rating filter
                VStack(alignment: .leading, spacing: 0) {
                    Text("Star Rating")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal)
                        .padding(.bottom, 6)

                    VStack(spacing: 0) {
                        ForEach(StarFilter.allOptions) { filter in
                            let count = allWords
                                .filter { $0.dateAdded >= selectedPeriod.startDate }
                                .filter { filter.matches($0) }
                                .count
                            Button {
                                selectedStarFilter = filter
                            } label: {
                                HStack {
                                    Image(systemName: selectedStarFilter == filter ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(selectedStarFilter == filter ? Theme.accent : Theme.textTertiary)

                                    if case .stars(let n) = filter {
                                        HStack(spacing: 2) {
                                            ForEach(1...n, id: \.self) { _ in
                                                Image(systemName: "star.fill")
                                                    .font(.caption2)
                                                    .foregroundStyle(Theme.warning)
                                            }
                                        }
                                    } else {
                                        Text(filter.label)
                                            .foregroundStyle(Theme.textPrimary)
                                    }

                                    Spacer()

                                    Text("\(count)")
                                        .font(.caption)
                                        .foregroundStyle(Theme.textSecondary)
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 10)
                            }
                            .buttonStyle(.plain)

                            if filter.id != StarFilter.allOptions.last?.id {
                                Divider()
                                    .overlay(Theme.separator)
                                    .padding(.leading)
                            }
                        }
                    }
                    .background(Theme.bgCard)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
                }
                .padding(.horizontal)

                Button {
                    startSession = true
                } label: {
                    Text("Start (\(sessionWords.count) cards)")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .controlSize(.large)
                .disabled(sessionWords.isEmpty)
                .padding(.horizontal)

                if !storeManager.isPro && filteredWords.count > ProConstants.freeFlashcardsPerSession {
                    Text("Free: \(ProConstants.freeFlashcardsPerSession) cards per session (\(filteredWords.count) available with Pro)")
                        .font(.caption)
                        .foregroundStyle(Theme.textTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer().frame(height: 16)
            }
        }
        .background(Theme.bg)
        .navigationTitle("Flashcards")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $startSession) {
            FlashCardSessionView(words: sessionWords)
        }
    }
}

struct FlashCardSessionView: View {
    let words: [SavedWord]

    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var knownCount = 0
    @State private var unknownCount = 0
    @State private var sessionDone = false
    @State private var shuffledWords: [SavedWord] = []

    var body: some View {
        VStack(spacing: 0) {
            if sessionDone {
                sessionSummary
            } else if !shuffledWords.isEmpty {
                cardView
            }
        }
        .background(Theme.bg)
        .navigationTitle("\(currentIndex + 1) / \(shuffledWords.count)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            shuffledWords = words.shuffled()
        }
    }

    private var cardView: some View {
        let word = shuffledWords[currentIndex]

        return VStack(spacing: 24) {
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.bgTertiary)
                        .frame(height: 6)
                    Capsule()
                        .fill(Theme.accent)
                        .frame(width: geo.size.width * CGFloat(currentIndex) / CGFloat(max(shuffledWords.count, 1)), height: 6)
                }
            }
            .frame(height: 6)
            .padding(.horizontal)
            .padding(.top)

            Spacer()

            // The card
            VStack(spacing: 20) {
                if let lang = word.sourceLang {
                    Text(lang.flag)
                        .font(.system(size: 40))
                }

                Text(word.displayForm)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)

                if let label = word.formLabel {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(Theme.accent)
                        .italic()
                }

                if isFlipped {
                    Divider()
                        .overlay(Theme.separator)
                        .padding(.horizontal, 40)

                    if let lang = word.targetLang {
                        Text(lang.flag)
                            .font(.title2)
                    }

                    Text(word.translatedWord)
                        .font(.system(size: 26))
                        .foregroundStyle(Theme.accentLight)
                        .multilineTextAlignment(.center)

                    if let context = word.contextSentence, !context.isEmpty {
                        Text(context)
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                            .italic()
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .padding(.horizontal)
                    }
                } else {
                    Text("Tap to reveal")
                        .font(.callout)
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            .padding(32)
            .frame(maxWidth: .infinity)
            .background(Theme.bgCard)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.border, lineWidth: 1))
            .shadow(color: Theme.accent.opacity(0.08), radius: 12, y: 4)
            .padding(.horizontal, 24)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isFlipped = true
                }
            }

            Spacer()

            // Action buttons
            if isFlipped {
                HStack(spacing: 20) {
                    Button {
                        markAndAdvance(known: false)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 44))
                            Text("Again")
                                .font(.caption.weight(.medium))
                        }
                        .foregroundStyle(Theme.danger)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)

                    Button {
                        markAndAdvance(known: true)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 44))
                            Text("Got it")
                                .font(.caption.weight(.medium))
                        }
                        .foregroundStyle(Theme.success)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 32)
            } else {
                Color.clear.frame(height: 80)
                    .padding(.bottom, 32)
            }
        }
    }

    private var sessionSummary: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "star.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.warning)

            Text("Session Complete!")
                .font(.title.bold())
                .foregroundStyle(Theme.textPrimary)

            VStack(spacing: 12) {
                HStack(spacing: 32) {
                    VStack {
                        Text("\(knownCount)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(Theme.success)
                        Text("Got it")
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                    }

                    VStack {
                        Text("\(unknownCount)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(Theme.danger)
                        Text("Again")
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }

                let total = knownCount + unknownCount
                if total > 0 {
                    let pct = Int(Double(knownCount) / Double(total) * 100)
                    Text("\(pct)% correct")
                        .font(.headline)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .padding()
            .background(Theme.bgCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.border, lineWidth: 1))

            Button("Restart") {
                restart()
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
            .controlSize(.large)

            Spacer()
        }
        .padding()
    }

    private func markAndAdvance(known: Bool) {
        if known {
            knownCount += 1
        } else {
            unknownCount += 1
        }

        if currentIndex + 1 < shuffledWords.count {
            isFlipped = false
            currentIndex += 1
        } else {
            sessionDone = true
        }
    }

    private func restart() {
        shuffledWords = words.shuffled()
        currentIndex = 0
        isFlipped = false
        knownCount = 0
        unknownCount = 0
        sessionDone = false
    }
}
