import Foundation

@MainActor
@Observable
final class CardStudyViewModel {
    let deck: Deck

    private(set) var cards: [Card] = []
    private(set) var currentIndex = 0
    private(set) var isSessionComplete = false

    var currentCard: Card? {
        guard currentIndex < cards.count else { return nil }
        return cards[currentIndex]
    }

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(cards.count)
    }

    var progressText: String {
        "\(currentIndex + 1) / \(cards.count)"
    }

    var cardsRemaining: Int {
        max(0, cards.count - currentIndex)
    }

    init(deck: Deck) {
        self.deck = deck
        loadAndShuffle()
    }

    func loadAndShuffle() {
        cards = fisherYatesShuffle(Array(deck.cards))
        currentIndex = 0
        isSessionComplete = false
    }

    func nextCard() {
        guard currentIndex < cards.count - 1 else {
            completeSession()
            return
        }
        currentIndex += 1
    }

    func previousCard() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
    }

    func shuffle() {
        HapticManager.selection()
        cards = fisherYatesShuffle(cards)
        currentIndex = 0
        isSessionComplete = false
    }

    func restart() {
        loadAndShuffle()
    }

    private func completeSession() {
        isSessionComplete = true
        HapticManager.studyComplete()
    }

    private func fisherYatesShuffle(_ array: [Card]) -> [Card] {
        var result = array
        guard result.count > 1 else { return result }

        for i in stride(from: result.count - 1, through: 1, by: -1) {
            let j = Int.random(in: 0...i)
            if i != j {
                result.swapAt(i, j)
            }
        }
        return result
    }
}
