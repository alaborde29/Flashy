import Foundation
import SwiftData
import SwiftUI
import FirebaseCore

@MainActor
@Observable
final class DependencyContainer {
    let modelContainer: ModelContainer
    let modelContext: ModelContext

    private(set) var deckRepository: DeckRepositoryProtocol
    private(set) var cardRepository: CardRepositoryProtocol
    private(set) var authService: AuthServiceProtocol
    private(set) var firebaseDeckRepository: FirebaseDeckRepository
    private(set) var firebaseCardRepository: FirebaseCardRepository

    var firebaseAuthService: FirebaseAuthService? {
        authService as? FirebaseAuthService
    }

    private static var firebaseConfigured = false

    private static func configureFirebaseIfNeeded() {
        guard !firebaseConfigured else { return }
        FirebaseApp.configure()
        firebaseConfigured = true
    }

    init() {
        Self.configureFirebaseIfNeeded()

        let schema = Schema([Deck.self, Card.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            self.modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Migration failed - delete old store and retry (development only)
            print("Migration failed, attempting to delete old store: \(error)")
            Self.deleteExistingStore()
            do {
                self.modelContainer = try ModelContainer(for: schema, configurations: [configuration])
            } catch {
                fatalError("Failed to create ModelContainer after reset: \(error)")
            }
        }

        self.modelContext = modelContainer.mainContext
        self.deckRepository = LocalDeckRepository(modelContext: modelContext)
        self.cardRepository = LocalCardRepository(modelContext: modelContext)
        self.authService = FirebaseAuthService()
        self.firebaseDeckRepository = FirebaseDeckRepository()
        self.firebaseCardRepository = FirebaseCardRepository()
    }

    private static func deleteExistingStore() {
        let fileManager = FileManager.default
        guard let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }

        let storeFiles = ["default.store", "default.store-shm", "default.store-wal"]
        for file in storeFiles {
            let url = appSupport.appendingPathComponent(file)
            try? fileManager.removeItem(at: url)
        }
    }

    init(inMemory: Bool) {
        Self.configureFirebaseIfNeeded()

        do {
            let schema = Schema([Deck.self, Card.self])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
            self.modelContainer = try ModelContainer(for: schema, configurations: [configuration])
            self.modelContext = modelContainer.mainContext
            self.deckRepository = LocalDeckRepository(modelContext: modelContext)
            self.cardRepository = LocalCardRepository(modelContext: modelContext)
            self.authService = FirebaseAuthService()
            self.firebaseDeckRepository = FirebaseDeckRepository()
            self.firebaseCardRepository = FirebaseCardRepository()
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}

private struct DependencyContainerKey: EnvironmentKey {
    static let defaultValue: DependencyContainer? = nil
}

extension EnvironmentValues {
    var dependencyContainer: DependencyContainer? {
        get { self[DependencyContainerKey.self] }
        set { self[DependencyContainerKey.self] = newValue }
    }
}
