import Foundation

protocol DeckRepositoryProtocol {
    func fetchAllDecks() async throws -> [Deck]
    func fetchDeck(by id: UUID) async throws -> Deck?
    func createDeck(_ deck: Deck) async throws
    func updateDeck(_ deck: Deck) async throws
    func deleteDeck(_ deck: Deck) async throws
}
