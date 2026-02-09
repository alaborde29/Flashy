import Foundation
import SwiftData

@MainActor
final class LocalCardRepository: CardRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchCards(for deck: Deck) async throws -> [Card] {
        let deckId = deck.id
        let descriptor = FetchDescriptor<Card>(
            predicate: #Predicate { $0.deck?.id == deckId },
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchCard(by id: UUID) async throws -> Card? {
        let descriptor = FetchDescriptor<Card>(predicate: #Predicate { $0.id == id })
        return try modelContext.fetch(descriptor).first
    }

    func createCard(_ card: Card, in deck: Deck) async throws {
        card.deck = deck
        deck.cards.append(card)
        deck.updatedAt = Date()
        modelContext.insert(card)
        try modelContext.save()
    }

    func updateCard(_ card: Card) async throws {
        card.updatedAt = Date()
        card.deck?.updatedAt = Date()
        try modelContext.save()
    }

    func deleteCard(_ card: Card) async throws {
        if let deck = card.deck {
            deck.cards.removeAll { $0.id == card.id }
            deck.updatedAt = Date()
        }
        modelContext.delete(card)
        try modelContext.save()
    }
}
