import Foundation

@MainActor
@Observable
final class DeckDetailViewModel {
    private let cardRepository: CardRepositoryProtocol

    let deck: Deck
    var cards: [Card] = []
    var isLoading = false
    var errorMessage: String?

    init(deck: Deck, cardRepository: CardRepositoryProtocol) {
        self.deck = deck
        self.cardRepository = cardRepository
    }

    func loadCards() async {
        isLoading = true
        errorMessage = nil

        do {
            cards = try await cardRepository.fetchCards(for: deck)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func deleteCard(_ card: Card) async {
        do {
            try await cardRepository.deleteCard(card)
            cards.removeAll { $0.id == card.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteCard(at offsets: IndexSet) async {
        for index in offsets {
            await deleteCard(cards[index])
        }
    }
}
