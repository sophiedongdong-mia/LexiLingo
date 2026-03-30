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

struct FlashCardPickerView: View {
    @Query(sort: \SavedWord.dateAdded, order: .reverse) private var allWords: [SavedWord]
    @State private var selectedPeriod: FlashCardPeriod = .lastWeek
    @State private var startSession = false

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "rectangle.on.rectangle.angled")
                .font(.system(size: 56))
                .foregroundStyle(.blue)
                .padding(.top, 24)

            Text("Flashcards")
                .font(.title.bold())

            Text("Choose a time period to review words you've saved.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(spacing: 0) {
                ForEach(FlashCardPeriod.allCases) { period in
                    let count = wordsFor(period).count
                    Button {
                        selectedPeriod = period
                    } label: {
                        HStack {
                            Image(systemName: selectedPeriod == period ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selectedPeriod == period ? .blue : .secondary)

                            Text(period.rawValue)
                                .foregroundStyle(.primary)

                            Spacer()

                            Text("\(count) word\(count == 1 ? "" : "s")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)

                    if period != FlashCardPeriod.allCases.last {
                        Divider().padding(.leading)
                    }
                }
            }
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)

            let selectedWords = wordsFor(selectedPeriod)

            Button {
                startSession = true
            } label: {
                Text("Start (\(selectedWords.count) cards)")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(selectedWords.isEmpty)
            .padding(.horizontal)

            Spacer()
        }
        .navigationTitle("Flashcards")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $startSession) {
            FlashCardSessionView(words: wordsFor(selectedPeriod))
        }
    }

    private func wordsFor(_ period: FlashCardPeriod) -> [SavedWord] {
        allWords.filter { $0.dateAdded >= period.startDate }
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
                        .fill(Color(.systemGray5))
                        .frame(height: 6)
                    Capsule()
                        .fill(Color.blue)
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
                    .multilineTextAlignment(.center)

                if let label = word.formLabel {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.blue)
                        .italic()
                }

                if isFlipped {
                    Divider()
                        .padding(.horizontal, 40)

                    if let lang = word.targetLang {
                        Text(lang.flag)
                            .font(.title2)
                    }

                    Text(word.translatedWord)
                        .font(.system(size: 26))
                        .foregroundStyle(.blue)
                        .multilineTextAlignment(.center)

                    if let context = word.contextSentence, !context.isEmpty {
                        Text(context)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .italic()
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .padding(.horizontal)
                    }
                } else {
                    Text("Tap to reveal")
                        .font(.callout)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(32)
            .frame(maxWidth: .infinity)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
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
                        .foregroundStyle(.red)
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
                        .foregroundStyle(.green)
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
                .foregroundStyle(.yellow)

            Text("Session Complete!")
                .font(.title.bold())

            VStack(spacing: 12) {
                HStack(spacing: 32) {
                    VStack {
                        Text("\(knownCount)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(.green)
                        Text("Got it")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    VStack {
                        Text("\(unknownCount)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(.red)
                        Text("Again")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                let total = knownCount + unknownCount
                if total > 0 {
                    let pct = Int(Double(knownCount) / Double(total) * 100)
                    Text("\(pct)% correct")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Button("Restart") {
                restart()
            }
            .buttonStyle(.borderedProminent)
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
