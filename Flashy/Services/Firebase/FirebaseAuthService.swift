import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
@Observable
final class FirebaseAuthService: AuthServiceProtocol {
    private let auth = Auth.auth()
    private let db = Firestore.firestore()

    private(set) var currentUser: User?
    nonisolated(unsafe) private var authStateListener: AuthStateDidChangeListenerHandle?

    var isAuthenticated: Bool { currentUser != nil }
    var currentUserId: String? { currentUser?.id }

    init() {
        setupAuthStateListener()
    }

    deinit {
        if let listener = authStateListener {
            Auth.auth().removeStateDidChangeListener(listener)
        }
    }

    private func setupAuthStateListener() {
        authStateListener = auth.addStateDidChangeListener { [weak self] _, firebaseUser in
            Task { @MainActor in
                if let firebaseUser {
                    await self?.fetchOrCreateUser(from: firebaseUser)
                } else {
                    self?.currentUser = nil
                }
            }
        }
    }

    private func fetchOrCreateUser(from firebaseUser: FirebaseAuth.User) async {
        let userRef = db.collection("users").document(firebaseUser.uid)

        do {
            let document = try await userRef.getDocument()

            if document.exists, let userDTO = try? document.data(as: UserDTO.self) {
                currentUser = userDTO.toUser()
            } else {
                // Create new user document
                let newUser = User(
                    id: firebaseUser.uid,
                    email: firebaseUser.email ?? "",
                    displayName: firebaseUser.displayName,
                    photoURL: firebaseUser.photoURL?.absoluteString
                )
                let userDTO = UserDTO(from: newUser)
                try userRef.setData(from: userDTO)
                currentUser = newUser
            }
        } catch {
            print("Error fetching/creating user: \(error)")
            // Fallback to basic user info from Firebase Auth
            currentUser = User(
                id: firebaseUser.uid,
                email: firebaseUser.email ?? "",
                displayName: firebaseUser.displayName,
                photoURL: firebaseUser.photoURL?.absoluteString
            )
        }
    }

    func signIn(email: String, password: String) async throws {
        do {
            let result = try await auth.signIn(withEmail: email, password: password)
            await fetchOrCreateUser(from: result.user)
        } catch let error as NSError {
            throw mapAuthError(error)
        }
    }

    func signUp(email: String, password: String) async throws {
        do {
            let result = try await auth.createUser(withEmail: email, password: password)
            await fetchOrCreateUser(from: result.user)
        } catch let error as NSError {
            throw mapAuthError(error)
        }
    }

    func signOut() async throws {
        do {
            try auth.signOut()
            currentUser = nil
        } catch let error as NSError {
            throw mapAuthError(error)
        }
    }

    func updateDisplayName(_ name: String) async throws {
        guard let firebaseUser = auth.currentUser else {
            throw AuthError.notAuthenticated
        }

        let changeRequest = firebaseUser.createProfileChangeRequest()
        changeRequest.displayName = name
        try await changeRequest.commitChanges()

        // Update Firestore
        let userRef = db.collection("users").document(firebaseUser.uid)
        try await userRef.updateData(["displayName": name, "updatedAt": FieldValue.serverTimestamp()])

        currentUser?.displayName = name
    }

    func sendPasswordReset(to email: String) async throws {
        do {
            try await auth.sendPasswordReset(withEmail: email)
        } catch let error as NSError {
            throw mapAuthError(error)
        }
    }

    func deleteAccount() async throws {
        guard let firebaseUser = auth.currentUser else {
            throw AuthError.notAuthenticated
        }

        // Delete user data from Firestore
        let userRef = db.collection("users").document(firebaseUser.uid)
        try await userRef.delete()

        // Delete Firebase Auth account
        try await firebaseUser.delete()
        currentUser = nil
    }

    private func mapAuthError(_ error: NSError) -> AuthError {
        guard let errorCode = AuthErrorCode(rawValue: error.code) else {
            return .unknown(error.localizedDescription)
        }

        switch errorCode {
        case .invalidEmail:
            return .invalidEmail
        case .wrongPassword:
            return .invalidCredentials
        case .userNotFound:
            return .userNotFound
        case .emailAlreadyInUse:
            return .emailAlreadyInUse
        case .weakPassword:
            return .weakPassword
        case .networkError:
            return .networkError
        case .requiresRecentLogin:
            return .requiresRecentLogin
        default:
            return .unknown(error.localizedDescription)
        }
    }
}
