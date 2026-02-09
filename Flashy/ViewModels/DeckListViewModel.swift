import Foundation

@MainActor
@Observable
final class DeckListViewModel {
    private let deckRepository: DeckRepositoryProtocol

    var decks: [Deck] = []
    var isLoading = false
    var errorMessage: String?

    init(deckRepository: DeckRepositoryProtocol) {
        self.deckRepository = deckRepository
    }

    func loadDecks() async {
        isLoading = true
        errorMessage = nil

        do {
            decks = try await deckRepository.fetchAllDecks()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func deleteDeck(_ deck: Deck) async {
        do {
            try await deckRepository.deleteDeck(deck)
            decks.removeAll { $0.id == deck.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteDeck(at offsets: IndexSet) async {
        for index in offsets {
            await deleteDeck(decks[index])
        }
    }
}
