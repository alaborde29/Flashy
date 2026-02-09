import Foundation

enum SyncStatus: String, Codable {
    case local
    case synced
    case pendingUpload
    case pendingDelete
}
