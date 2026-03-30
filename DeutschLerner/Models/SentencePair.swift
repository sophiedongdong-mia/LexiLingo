import Foundation

struct SentencePair: Identifiable {
    let id = UUID()
    let source: String
    var translated: String
}
