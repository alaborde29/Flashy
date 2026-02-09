import Foundation
import SwiftData

@Model
final class Card {
    @Attribute(.unique) var id: UUID
    var firebaseId: String?
    var title: String
    var frontContent: String
    var backContent: String
    @Attribute(.externalStorage) var imageData: Data?
    var imageURL: String?
    var createdAt: Date
    var updatedAt: Date
    var deck: Deck?

    // Quiz card fields (defaults for migration compatibility)
    var isQuizCard: Bool = false
    var quizOptions: [String] = []
    var correctAnswerIndex: Int = 0

    static let contentMaxLength = 1000
    static let maxQuizOptions = 4

    init(
        id: UUID = UUID(),
        firebaseId: String? = nil,
        title: String,
        frontContent: String,
        backContent: String,
        imageData: Data? = nil,
        imageURL: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        deck: Deck? = nil,
        isQuizCard: Bool = false,
        quizOptions: [String] = [],
        correctAnswerIndex: Int = 0
    ) {
        self.id = id
        self.firebaseId = firebaseId
        self.title = title
        self.frontContent = String(frontContent.prefix(Self.contentMaxLength))
        self.backContent = String(backContent.prefix(Self.contentMaxLength))
        self.imageData = imageData
        self.imageURL = imageURL
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deck = deck
        self.isQuizCard = isQuizCard
        self.quizOptions = quizOptions
        self.correctAnswerIndex = correctAnswerIndex
    }

    func duplicate() -> Card {
        Card(
            title: "\(title) (Copy)",
            frontContent: frontContent,
            backContent: backContent,
            imageData: imageData,
            deck: deck,
            isQuizCard: isQuizCard,
            quizOptions: quizOptions,
            correctAnswerIndex: correctAnswerIndex
        )
    }
}
