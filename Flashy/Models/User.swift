import Foundation

struct User: Codable, Identifiable, Equatable {
    let id: String
    var email: String
    var displayName: String?
    var photoURL: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String,
        email: String,
        displayName: String? = nil,
        photoURL: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.photoURL = photoURL
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
