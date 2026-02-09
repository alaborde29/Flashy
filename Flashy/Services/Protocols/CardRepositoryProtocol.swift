import Foundation

protocol CardRepositoryProtocol {
    func fetchCards(for deck: Deck) async throws -> [Card]
    func fetchCard(by id: UUID) async throws -> Card?
    func createCard(_ card: Card, in deck: Deck) async throws
    func updateCard(_ card: Card) async throws
    func deleteCard(_ card: Card) async throws
}
