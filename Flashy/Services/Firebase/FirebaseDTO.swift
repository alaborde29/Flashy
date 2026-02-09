import Foundation
import FirebaseFirestore

// MARK: - Deck DTO for Firestore

struct DeckDTO: Codable {
    @DocumentID var id: String?
    let localId: String
    let title: String
    let descriptionText: String?
    let colorHex: String
    let iconName: String?
    let imageURL: String?
    let authorId: String
    let authorName: String?
    let isPublic: Bool
    let downloadCount: Int
    let likeCount: Int
    let likedByUserIds: [String]
    let tags: [String]
    let cardCount: Int
    @ServerTimestamp var createdAt: Timestamp?
    @ServerTimestamp var updatedAt: Timestamp?

    init(from deck: Deck, authorId: String, authorName: String?) {
        self.id = deck.firebaseId
        self.localId = deck.id.uuidString
        self.title = deck.title
        self.descriptionText = deck.descriptionText
        self.colorHex = deck.colorHex
        self.iconName = deck.iconName
        self.imageURL = deck.imageURL
        self.authorId = authorId
        self.authorName = authorName
        self.isPublic = deck.isPublic
        self.downloadCount = deck.downloadCount
        self.likeCount = deck.likeCount
        self.likedByUserIds = deck.likedByUserIds
        self.tags = deck.tags
        self.cardCount = deck.cards.count
        self.createdAt = Timestamp(date: deck.createdAt)
        self.updatedAt = Timestamp(date: deck.updatedAt)
    }

    /// Creates a copy with updated like state
    func withLikeToggled(userId: String, isCurrentlyLiked: Bool) -> DeckDTO {
        var copy = self
        if isCurrentlyLiked {
            copy = DeckDTO(
                id: id,
                localId: localId,
                title: title,
                descriptionText: descriptionText,
                colorHex: colorHex,
                iconName: iconName,
                imageURL: imageURL,
                authorId: authorId,
                authorName: authorName,
                isPublic: isPublic,
                downloadCount: downloadCount,
                likeCount: max(0, likeCount - 1),
                likedByUserIds: likedByUserIds.filter { $0 != userId },
                tags: tags,
                cardCount: cardCount,
                createdAt: createdAt,
                updatedAt: updatedAt
            )
        } else {
            copy = DeckDTO(
                id: id,
                localId: localId,
                title: title,
                descriptionText: descriptionText,
                colorHex: colorHex,
                iconName: iconName,
                imageURL: imageURL,
                authorId: authorId,
                authorName: authorName,
                isPublic: isPublic,
                downloadCount: downloadCount,
                likeCount: likeCount + 1,
                likedByUserIds: likedByUserIds + [userId],
                tags: tags,
                cardCount: cardCount,
                createdAt: createdAt,
                updatedAt: updatedAt
            )
        }
        return copy
    }

    /// Memberwise initializer for creating copies
    init(
        id: String?,
        localId: String,
        title: String,
        descriptionText: String?,
        colorHex: String,
        iconName: String?,
        imageURL: String?,
        authorId: String,
        authorName: String?,
        isPublic: Bool,
        downloadCount: Int,
        likeCount: Int,
        likedByUserIds: [String],
        tags: [String],
        cardCount: Int,
        createdAt: Timestamp?,
        updatedAt: Timestamp?
    ) {
        self.id = id
        self.localId = localId
        self.title = title
        self.descriptionText = descriptionText
        self.colorHex = colorHex
        self.iconName = iconName
        self.imageURL = imageURL
        self.authorId = authorId
        self.authorName = authorName
        self.isPublic = isPublic
        self.downloadCount = downloadCount
        self.likeCount = likeCount
        self.likedByUserIds = likedByUserIds
        self.tags = tags
        self.cardCount = cardCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    func toDeck() -> Deck {
        Deck(
            id: UUID(uuidString: localId) ?? UUID(),
            firebaseId: id,
            title: title,
            descriptionText: descriptionText,
            colorHex: colorHex,
            iconName: iconName,
            imageURL: imageURL,
            createdAt: createdAt?.dateValue() ?? Date(),
            updatedAt: updatedAt?.dateValue() ?? Date(),
            authorId: authorId,
            authorName: authorName,
            isPublic: isPublic,
            downloadCount: downloadCount,
            likeCount: likeCount,
            likedByUserIds: likedByUserIds,
            tags: tags
        )
    }
}

// MARK: - Card DTO for Firestore

struct CardDTO: Codable {
    @DocumentID var id: String?
    let localId: String
    let deckFirebaseId: String
    let title: String
    let frontContent: String
    let backContent: String
    let imageURL: String?
    let isQuizCard: Bool
    let quizOptions: [String]
    let correctAnswerIndex: Int
    @ServerTimestamp var createdAt: Timestamp?
    @ServerTimestamp var updatedAt: Timestamp?

    init(from card: Card, deckFirebaseId: String) {
        self.id = card.firebaseId
        self.localId = card.id.uuidString
        self.deckFirebaseId = deckFirebaseId
        self.title = card.title
        self.frontContent = card.frontContent
        self.backContent = card.backContent
        self.imageURL = card.imageURL
        self.isQuizCard = card.isQuizCard
        self.quizOptions = card.quizOptions
        self.correctAnswerIndex = card.correctAnswerIndex
        self.createdAt = Timestamp(date: card.createdAt)
        self.updatedAt = Timestamp(date: card.updatedAt)
    }

    func toCard() -> Card {
        Card(
            id: UUID(uuidString: localId) ?? UUID(),
            firebaseId: id,
            title: title,
            frontContent: frontContent,
            backContent: backContent,
            imageURL: imageURL,
            createdAt: createdAt?.dateValue() ?? Date(),
            updatedAt: updatedAt?.dateValue() ?? Date(),
            isQuizCard: isQuizCard,
            quizOptions: quizOptions,
            correctAnswerIndex: correctAnswerIndex
        )
    }
}

// MARK: - User DTO for Firestore

struct UserDTO: Codable {
    @DocumentID var id: String?
    let email: String
    let displayName: String?
    let photoURL: String?
    @ServerTimestamp var createdAt: Timestamp?
    @ServerTimestamp var updatedAt: Timestamp?

    init(from user: User) {
        self.id = user.id
        self.email = user.email
        self.displayName = user.displayName
        self.photoURL = user.photoURL
        self.createdAt = Timestamp(date: user.createdAt)
        self.updatedAt = Timestamp(date: user.updatedAt)
    }

    func toUser() -> User {
        User(
            id: id ?? "",
            email: email,
            displayName: displayName,
            photoURL: photoURL,
            createdAt: createdAt?.dateValue() ?? Date(),
            updatedAt: updatedAt?.dateValue() ?? Date()
        )
    }
}
