import Foundation
import FirebaseFirestore

final class FirebaseDeckRepository {
    private let db = Firestore.firestore()
    private let decksCollection = "decks"
    private let cardsCollection = "cards"

    // MARK: - User's Own Decks

    func fetchUserDecks(userId: String) async throws -> [DeckDTO] {
        let snapshot = try await db.collection(decksCollection)
            .whereField("authorId", isEqualTo: userId)
            .order(by: "updatedAt", descending: true)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: DeckDTO.self) }
    }

    func createDeck(_ deck: Deck, userId: String, userName: String?) async throws -> String {
        let deckDTO = DeckDTO(from: deck, authorId: userId, authorName: userName)
        let docRef = try db.collection(decksCollection).addDocument(from: deckDTO)
        return docRef.documentID
    }

    func updateDeck(_ deck: Deck, userId: String, userName: String?) async throws {
        guard let firebaseId = deck.firebaseId else { return }

        let deckDTO = DeckDTO(from: deck, authorId: userId, authorName: userName)
        try db.collection(decksCollection).document(firebaseId).setData(from: deckDTO, merge: true)
    }

    func deleteDeck(_ deck: Deck) async throws {
        guard let firebaseId = deck.firebaseId else { return }

        // Delete all cards in the deck first
        let cardsSnapshot = try await db.collection(cardsCollection)
            .whereField("deckFirebaseId", isEqualTo: firebaseId)
            .getDocuments()

        let batch = db.batch()
        for doc in cardsSnapshot.documents {
            batch.deleteDocument(doc.reference)
        }

        // Delete the deck
        batch.deleteDocument(db.collection(decksCollection).document(firebaseId))
        try await batch.commit()
    }

    // MARK: - Marketplace / Public Decks

    func fetchPublicDecks(limit: Int = 50) async throws -> [DeckDTO] {
        let snapshot = try await db.collection(decksCollection)
            .whereField("isPublic", isEqualTo: true)
            .order(by: "downloadCount", descending: true)
            .limit(to: limit)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: DeckDTO.self) }
    }

    func searchPublicDecks(query: String, limit: Int = 50) async throws -> [DeckDTO] {
        // Firestore doesn't support full-text search, so we search by title prefix
        let endQuery = query + "\u{f8ff}"
        let snapshot = try await db.collection(decksCollection)
            .whereField("isPublic", isEqualTo: true)
            .whereField("title", isGreaterThanOrEqualTo: query)
            .whereField("title", isLessThan: endQuery)
            .limit(to: limit)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: DeckDTO.self) }
    }

    func fetchPublicDecksByTag(_ tag: String, limit: Int = 50) async throws -> [DeckDTO] {
        let snapshot = try await db.collection(decksCollection)
            .whereField("isPublic", isEqualTo: true)
            .whereField("tags", arrayContains: tag)
            .order(by: "downloadCount", descending: true)
            .limit(to: limit)
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: DeckDTO.self) }
    }

    func incrementDownloadCount(deckId: String) async throws {
        let deckRef = db.collection(decksCollection).document(deckId)
        try await deckRef.updateData(["downloadCount": FieldValue.increment(Int64(1))])
    }

    func publishDeck(_ deck: Deck) async throws {
        guard let firebaseId = deck.firebaseId else { return }
        try await db.collection(decksCollection).document(firebaseId)
            .updateData(["isPublic": true, "updatedAt": FieldValue.serverTimestamp()])
    }

    func unpublishDeck(_ deck: Deck) async throws {
        guard let firebaseId = deck.firebaseId else { return }
        try await db.collection(decksCollection).document(firebaseId)
            .updateData(["isPublic": false, "updatedAt": FieldValue.serverTimestamp()])
    }

    // MARK: - Like / Unlike Deck

    func toggleLike(deckId: String, userId: String, isLiked: Bool) async throws {
        let deckRef = db.collection(decksCollection).document(deckId)

        if isLiked {
            // Unlike - remove user from array and decrement count
            try await deckRef.updateData([
                "likedByUserIds": FieldValue.arrayRemove([userId]),
                "likeCount": FieldValue.increment(Int64(-1))
            ])
        } else {
            // Like - add user to array and increment count
            try await deckRef.updateData([
                "likedByUserIds": FieldValue.arrayUnion([userId]),
                "likeCount": FieldValue.increment(Int64(1))
            ])
        }
    }

    // MARK: - Download / Copy Deck

    func downloadDeck(deckId: String, toUserId: String, userName: String?) async throws -> DeckDTO {
        // Get the original deck
        let deckDoc = try await db.collection(decksCollection).document(deckId).getDocument()
        guard var originalDeck = try? deckDoc.data(as: DeckDTO.self) else {
            throw FirebaseError.deckNotFound
        }

        // Get all cards from the original deck
        let cardsSnapshot = try await db.collection(cardsCollection)
            .whereField("deckFirebaseId", isEqualTo: deckId)
            .getDocuments()

        let originalCards = cardsSnapshot.documents.compactMap { try? $0.data(as: CardDTO.self) }

        // Create new deck for the user
        let newDeckRef = db.collection(decksCollection).document()
        let newDeckData: [String: Any] = [
            "localId": UUID().uuidString,
            "title": originalDeck.title,
            "descriptionText": originalDeck.descriptionText as Any,
            "colorHex": originalDeck.colorHex,
            "iconName": originalDeck.iconName as Any,
            "imageURL": originalDeck.imageURL as Any,
            "authorId": toUserId,
            "authorName": userName as Any,
            "isPublic": false,
            "downloadCount": 0,
            "likeCount": 0,
            "likedByUserIds": [],
            "tags": originalDeck.tags,
            "cardCount": originalCards.count,
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]

        let batch = db.batch()
        batch.setData(newDeckData, forDocument: newDeckRef)

        // Copy all cards
        for card in originalCards {
            let newCardRef = db.collection(cardsCollection).document()
            let newCardData: [String: Any] = [
                "localId": UUID().uuidString,
                "deckFirebaseId": newDeckRef.documentID,
                "title": card.title,
                "frontContent": card.frontContent,
                "backContent": card.backContent,
                "imageURL": card.imageURL as Any,
                "isQuizCard": card.isQuizCard,
                "quizOptions": card.quizOptions,
                "correctAnswerIndex": card.correctAnswerIndex,
                "createdAt": FieldValue.serverTimestamp(),
                "updatedAt": FieldValue.serverTimestamp()
            ]
            batch.setData(newCardData, forDocument: newCardRef)
        }

        // Increment download count on original
        let originalRef = db.collection(decksCollection).document(deckId)
        batch.updateData(["downloadCount": FieldValue.increment(Int64(1))], forDocument: originalRef)

        try await batch.commit()

        // Return the new deck
        let newDeckDoc = try await newDeckRef.getDocument()
        guard let newDeck = try? newDeckDoc.data(as: DeckDTO.self) else {
            throw FirebaseError.unknown("Failed to create deck copy")
        }

        return newDeck
    }
}

// MARK: - Firebase Card Repository

final class FirebaseCardRepository {
    private let db = Firestore.firestore()
    private let cardsCollection = "cards"
    private let decksCollection = "decks"

    func fetchCards(forDeckId deckId: String) async throws -> [CardDTO] {
        let snapshot = try await db.collection(cardsCollection)
            .whereField("deckFirebaseId", isEqualTo: deckId)
            .order(by: "createdAt")
            .getDocuments()

        return snapshot.documents.compactMap { try? $0.data(as: CardDTO.self) }
    }

    func createCard(_ card: Card, deckFirebaseId: String) async throws -> String {
        let cardDTO = CardDTO(from: card, deckFirebaseId: deckFirebaseId)
        let docRef = try db.collection(cardsCollection).addDocument(from: cardDTO)

        // Update card count on deck
        try await db.collection(decksCollection).document(deckFirebaseId)
            .updateData([
                "cardCount": FieldValue.increment(Int64(1)),
                "updatedAt": FieldValue.serverTimestamp()
            ])

        return docRef.documentID
    }

    func updateCard(_ card: Card, deckFirebaseId: String) async throws {
        guard let firebaseId = card.firebaseId else { return }

        let cardDTO = CardDTO(from: card, deckFirebaseId: deckFirebaseId)
        try db.collection(cardsCollection).document(firebaseId).setData(from: cardDTO, merge: true)

        // Update deck timestamp
        try await db.collection(decksCollection).document(deckFirebaseId)
            .updateData(["updatedAt": FieldValue.serverTimestamp()])
    }

    func deleteCard(_ card: Card, deckFirebaseId: String) async throws {
        guard let firebaseId = card.firebaseId else { return }

        try await db.collection(cardsCollection).document(firebaseId).delete()

        // Update card count on deck
        try await db.collection(decksCollection).document(deckFirebaseId)
            .updateData([
                "cardCount": FieldValue.increment(Int64(-1)),
                "updatedAt": FieldValue.serverTimestamp()
            ])
    }

    func duplicateCard(_ card: Card, deckFirebaseId: String) async throws -> String {
        let duplicated = card.duplicate()
        return try await createCard(duplicated, deckFirebaseId: deckFirebaseId)
    }
}

// MARK: - Firebase Errors

enum FirebaseError: Error, LocalizedError {
    case deckNotFound
    case cardNotFound
    case unauthorized
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .deckNotFound:
            return "Deck not found"
        case .cardNotFound:
            return "Card not found"
        case .unauthorized:
            return "You don't have permission to perform this action"
        case .unknown(let message):
            return message
        }
    }
}
