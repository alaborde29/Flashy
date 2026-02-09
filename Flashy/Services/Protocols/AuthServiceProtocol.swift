import Foundation

protocol AuthServiceProtocol {
    var isAuthenticated: Bool { get }
    var currentUserId: String? { get }

    func signIn(email: String, password: String) async throws
    func signOut() async throws
    func signUp(email: String, password: String) async throws
}
