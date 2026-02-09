import Foundation
import SwiftData

@Model
final class Deck {
    @Attribute(.unique) var id: UUID
    var firebaseId: String?
    var title: String
    var descriptionText: String?
    var colorHex: String
    var iconName: String?
    @Attribute(.externalStorage) var imageData: Data?
    var imageURL: String?
    var createdAt: Date
    var updatedAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Card.deck) var cards: [Card]
    var syncStatusRaw: String

    // Marketplace & sharing fields (defaults for migration compatibility)
    var authorId: String?
    var authorName: String?
    var isPublic: Bool = false
    var downloadCount: Int = 0
    var likeCount: Int = 0
    var likedByUserIds: [String] = []
    var tags: [String] = []

    var syncStatus: SyncStatus {
        get { SyncStatus(rawValue: syncStatusRaw) ?? .local }
        set { syncStatusRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        firebaseId: String? = nil,
        title: String,
        descriptionText: String? = nil,
        colorHex: String = "#007AFF",
        iconName: String? = nil,
        imageData: Data? = nil,
        imageURL: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        cards: [Card] = [],
        syncStatus: SyncStatus = .local,
        authorId: String? = nil,
        authorName: String? = nil,
        isPublic: Bool = false,
        downloadCount: Int = 0,
        likeCount: Int = 0,
        likedByUserIds: [String] = [],
        tags: [String] = []
    ) {
        self.id = id
        self.firebaseId = firebaseId
        self.title = title
        self.descriptionText = descriptionText
        self.colorHex = colorHex
        self.iconName = iconName
        self.imageData = imageData
        self.imageURL = imageURL
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.cards = cards
        self.syncStatusRaw = syncStatus.rawValue
        self.authorId = authorId
        self.authorName = authorName
        self.isPublic = isPublic
        self.downloadCount = downloadCount
        self.likeCount = likeCount
        self.likedByUserIds = likedByUserIds
        self.tags = tags
    }
}
