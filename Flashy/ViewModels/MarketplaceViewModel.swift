import Foundation

@MainActor
@Observable
final class MarketplaceViewModel {
    private let firebaseDeckRepository: FirebaseDeckRepository
    private let localDeckRepository: DeckRepositoryProtocol
    private let cardRepository: CardRepositoryProtocol
    private let authService: FirebaseAuthService

    var publicDecks: [DeckDTO] = []
    var searchResults: [DeckDTO] = []
    var isLoading = false
    var isSearching = false
    var isDownloading = false
    var errorMessage: String?
    var successMessage: String?
    var searchQuery = ""

    var displayedDecks: [DeckDTO] {
        searchQuery.isEmpty ? publicDecks : searchResults
    }

    var currentUserId: String? {
        authService.currentUserId
    }

    init(
        firebaseDeckRepository: FirebaseDeckRepository,
        localDeckRepository: DeckRepositoryProtocol,
        cardRepository: CardRepositoryProtocol,
        authService: FirebaseAuthService
    ) {
        self.firebaseDeckRepository = firebaseDeckRepository
        self.localDeckRepository = localDeckRepository
        self.cardRepository = cardRepository
        self.authService = authService
    }

    func loadPublicDecks() async {
        isLoading = true
        errorMessage = nil

        do {
            publicDecks = try await firebaseDeckRepository.fetchPublicDecks()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func search() async {
        guard !searchQuery.isEmpty else {
            searchResults = []
            return
        }

        isSearching = true

        do {
            searchResults = try await firebaseDeckRepository.searchPublicDecks(query: searchQuery)
        } catch {
            errorMessage = error.localizedDescription
        }

        isSearching = false
    }

    func searchByTag(_ tag: String) async {
        isSearching = true

        do {
            searchResults = try await firebaseDeckRepository.fetchPublicDecksByTag(tag)
            searchQuery = "#\(tag)"
        } catch {
            errorMessage = error.localizedDescription
        }

        isSearching = false
    }

    func downloadDeck(_ deckDTO: DeckDTO) async {
        guard let deckId = deckDTO.id,
              let userId = authService.currentUserId else {
            errorMessage = "Please sign in to download decks"
            return
        }

        isDownloading = true
        errorMessage = nil
        successMessage = nil

        do {
            // Download from Firebase (creates copy for user)
            let newDeckDTO = try await firebaseDeckRepository.downloadDeck(
                deckId: deckId,
                toUserId: userId,
                userName: authService.currentUser?.displayName
            )

            // Create local copy
            let localDeck = newDeckDTO.toDeck()
            try await localDeckRepository.createDeck(localDeck)

            // Download and create local cards
            if let newDeckId = newDeckDTO.id {
                let cardDTOs = try await FirebaseCardRepository().fetchCards(forDeckId: newDeckId)
                for cardDTO in cardDTOs {
                    let card = cardDTO.toCard()
                    try await cardRepository.createCard(card, in: localDeck)
                }
            }

            successMessage = "Deck downloaded successfully!"
            HapticManager.notification(.success)
        } catch {
            errorMessage = error.localizedDescription
            HapticManager.error()
        }

        isDownloading = false
    }

    func clearSearch() {
        searchQuery = ""
        searchResults = []
    }

    func toggleLike(for deck: DeckDTO) async {
        guard let deckId = deck.id,
              let userId = authService.currentUserId else {
            errorMessage = "Please sign in to like decks"
            return
        }

        do {
            let isCurrentlyLiked = deck.likedByUserIds.contains(userId)
            try await firebaseDeckRepository.toggleLike(deckId: deckId, userId: userId, isLiked: isCurrentlyLiked)

            // Update local state using helper method
            if let index = publicDecks.firstIndex(where: { $0.id == deckId }) {
                publicDecks[index] = publicDecks[index].withLikeToggled(userId: userId, isCurrentlyLiked: isCurrentlyLiked)
            }

            // Also update search results if applicable
            if let index = searchResults.firstIndex(where: { $0.id == deckId }) {
                searchResults[index] = searchResults[index].withLikeToggled(userId: userId, isCurrentlyLiked: isCurrentlyLiked)
            }

            HapticManager.impact(.light)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
