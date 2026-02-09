import Foundation

final class StubAuthService: AuthServiceProtocol {
    var isAuthenticated: Bool { false }
    var currentUserId: String? { nil }

    func signIn(email: String, password: String) async throws {
        // Placeholder for future Firebase implementation
        throw AuthError.notImplemented
    }

    func signOut() async throws {
        // Placeholder for future Firebase implementation
        throw AuthError.notImplemented
    }

    func signUp(email: String, password: String) async throws {
        // Placeholder for future Firebase implementation
        throw AuthError.notImplemented
    }
}

enum AuthError: Error, LocalizedError {
    case notImplemented
    case notAuthenticated
    case invalidCredentials
    case invalidEmail
    case userNotFound
    case emailAlreadyInUse
    case weakPassword
    case requiresRecentLogin
    case networkError
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .notImplemented:
            return "Authentication is not yet implemented"
        case .notAuthenticated:
            return "You must be signed in to perform this action"
        case .invalidCredentials:
            return "Invalid email or password"
        case .invalidEmail:
            return "Please enter a valid email address"
        case .userNotFound:
            return "No account found with this email"
        case .emailAlreadyInUse:
            return "An account already exists with this email"
        case .weakPassword:
            return "Password must be at least 6 characters"
        case .requiresRecentLogin:
            return "Please sign in again to complete this action"
        case .networkError:
            return "Network connection failed"
        case .unknown(let message):
            return message
        }
    }
}
