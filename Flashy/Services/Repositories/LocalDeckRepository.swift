import Foundation
import SwiftData

@MainActor
final class LocalDeckRepository: DeckRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAllDecks() async throws -> [Deck] {
        let descriptor = FetchDescriptor<Deck>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)])
        return try modelContext.fetch(descriptor)
    }

    func fetchDeck(by id: UUID) async throws -> Deck? {
        let descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.id == id })
        return try modelContext.fetch(descriptor).first
    }

    func createDeck(_ deck: Deck) async throws {
        modelContext.insert(deck)
        try modelContext.save()
    }

    func updateDeck(_ deck: Deck) async throws {
        deck.updatedAt = Date()
        try modelContext.save()
    }

    func deleteDeck(_ deck: Deck) async throws {
        modelContext.delete(deck)
        try modelContext.save()
    }
}
