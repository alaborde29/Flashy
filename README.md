# Flashy

A modern iOS flashcard application built with SwiftUI, SwiftData, and Firebase. Features a beautiful dark theme UI, cloud sync, marketplace for sharing decks, and an engaging study experience with swipe gestures and animations.

## Screenshots

*Coming soon*

---

## Architecture Overview

Flashy follows a **Clean MVVM + Repository Pattern** architecture, designed for offline-first usage with seamless cloud synchronization.

```
┌─────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                        │
│         Views (SwiftUI) + ViewModels (@Observable)              │
├─────────────────────────────────────────────────────────────────┤
│                         DOMAIN LAYER                             │
│              Services + Repository Protocols                     │
├─────────────────────────────────────────────────────────────────┤
│                          DATA LAYER                              │
│    LocalRepository (SwiftData)  ←→  FirebaseRepository          │
└─────────────────────────────────────────────────────────────────┘
```

---

## Project Structure

```
Flashy/
├── FlashyApp.swift                 # App entry point
├── ContentView.swift               # Main tab container
│
├── Models/
│   ├── Deck.swift                  # Deck entity (SwiftData)
│   ├── Card.swift                  # Card entity (SwiftData)
│   ├── User.swift                  # User model
│   └── SyncStatus.swift            # Sync state enum
│
├── Views/
│   ├── Decks/
│   │   ├── DeckListView.swift      # Grid of user's decks
│   │   ├── DeckDetailView.swift    # Deck info + cards list
│   │   ├── DeckEditorView.swift    # Create/edit deck form
│   │   └── DeckRowView.swift       # Deck list row component
│   │
│   ├── Cards/
│   │   ├── CardEditorView.swift    # Create/edit card form
│   │   └── CardRowView.swift       # Card list row component
│   │
│   ├── Study/
│   │   ├── CardStudySessionView.swift  # Full-screen study mode
│   │   └── StudyCompleteView.swift     # Session completion screen
│   │
│   ├── Components/
│   │   ├── FlashcardView.swift     # Swipeable flashcard + quiz card
│   │   ├── CustomComponents.swift  # Reusable UI components
│   │   ├── CustomTabBar.swift      # Floating bottom tab bar
│   │   ├── EmptyStateView.swift    # Empty state placeholders
│   │   └── MarkdownContentView.swift   # Markdown renderer
│   │
│   ├── Marketplace/
│   │   └── MarketplaceView.swift   # Public decks discovery
│   │
│   ├── Auth/
│   │   ├── AuthView.swift          # Sign in/up screen
│   │   └── ProfileView.swift       # User profile screen
│   │
│   └── Settings/
│       └── SettingsView.swift      # App settings
│
├── ViewModels/
│   ├── DeckListViewModel.swift     # Deck list logic
│   ├── DeckDetailViewModel.swift   # Deck detail logic
│   ├── DeckEditorViewModel.swift   # Deck form logic
│   ├── CardEditorViewModel.swift   # Card form logic
│   ├── CardStudyViewModel.swift    # Study session logic
│   └── MarketplaceViewModel.swift  # Marketplace logic
│
├── Services/
│   ├── Protocols/
│   │   ├── DeckRepositoryProtocol.swift  # Deck CRUD interface
│   │   ├── CardRepositoryProtocol.swift  # Card CRUD interface
│   │   └── AuthServiceProtocol.swift     # Auth interface
│   │
│   ├── Repositories/
│   │   ├── LocalDeckRepository.swift     # SwiftData deck storage
│   │   └── LocalCardRepository.swift     # SwiftData card storage
│   │
│   ├── Firebase/
│   │   ├── FirebaseAuthService.swift     # Firebase Authentication
│   │   ├── FirebaseDeckRepository.swift  # Firestore deck operations
│   │   └── FirebaseDTO.swift             # Data transfer objects
│   │
│   └── Stubs/
│       └── StubAuthService.swift         # Mock auth for previews
│
├── Navigation/
│   └── AppRouter.swift             # Navigation state management
│
└── Utilities/
    ├── DependencyContainer.swift   # Dependency injection
    ├── DesignSystem.swift          # AppTheme, colors, gradients
    ├── HapticManager.swift         # Haptic feedback
    └── Extensions/
        └── Color+Hex.swift         # Hex color support
```

---

## Data Models

### Deck

```swift
@Model
final class Deck {
    var id: UUID
    var firebaseId: String?
    var title: String
    var descriptionText: String?
    var colorHex: String
    var iconName: String?
    var imageData: Data?           // Cover image
    var imageURL: String?          // Firebase Storage URL
    var createdAt: Date
    var updatedAt: Date
    var cards: [Card]              // Cascade delete relationship
    var syncStatus: SyncStatus

    // Marketplace fields
    var authorId: String?
    var authorName: String?
    var isPublic: Bool
    var downloadCount: Int
    var likeCount: Int
    var likedByUserIds: [String]
    var tags: [String]
}
```

### Card

```swift
@Model
final class Card {
    var id: UUID
    var firebaseId: String?
    var title: String
    var frontContent: String       // Question
    var backContent: String        // Answer
    var imageData: Data?
    var imageURL: String?
    var deck: Deck?

    // Quiz card fields
    var isQuizCard: Bool
    var quizOptions: [String]      // Max 4 options
    var correctAnswerIndex: Int

    static let contentMaxLength = 1000
    static let maxQuizOptions = 4
}
```

---

## Key Features

### 1. Flashcard Study Experience
- **Tap to flip**: 3D rotation animation reveals the answer
- **Swipe left**: Advances to the next card with spring animation
- **Quiz mode**: Multiple choice questions with instant feedback
- **Shuffle**: Randomize card order each session
- **Progress tracking**: Visual progress indicator

### 2. Deck Management
- Create decks with custom colors, icons, and cover images
- Add tags for organization
- Support for regular flashcards and quiz cards
- Duplicate and edit cards

### 3. Cloud Marketplace
- Share decks publicly
- Browse community-created decks
- Search by title or tags
- Like and download decks
- Download count tracking

### 4. Offline-First Design
- All data stored locally with SwiftData
- Works without internet connection
- Syncs to Firebase when online

---

## Design System

The app uses a consistent dark theme with gradient accents:

```swift
struct AppTheme {
    // Backgrounds
    static let background = Color(hex: "#0D0D0F")
    static let surface = Color(hex: "#1A1A1F")
    static let surfaceLight = Color(hex: "#252530")

    // Text
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    static let textTertiary = Color.white.opacity(0.4)

    // Accent gradients
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: "#667EEA"), Color(hex: "#764BA2")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Status colors
    static let success = Color(hex: "#43E97B")
    static let warning = Color(hex: "#FFA726")
    static let error = Color(hex: "#FF5252")
}
```

### Deck Color Palettes

Each deck can have one of 8 gradient themes:
- Purple (default)
- Blue
- Teal
- Green
- Orange
- Pink
- Red
- Indigo

---

## Dependency Injection

The `DependencyContainer` manages all app dependencies:

```swift
@MainActor
final class DependencyContainer {
    let modelContainer: ModelContainer      // SwiftData
    let modelContext: ModelContext

    var deckRepository: DeckRepositoryProtocol
    var cardRepository: CardRepositoryProtocol
    var authService: AuthServiceProtocol
    var firebaseDeckRepository: FirebaseDeckRepository
    var firebaseCardRepository: FirebaseCardRepository
}
```

Injected via SwiftUI Environment:

```swift
ContentView()
    .environment(\.dependencyContainer, container)
    .environment(\.appRouter, router)
    .modelContainer(container.modelContainer)
```

---

## Firebase Integration

### Firestore Collections

```
firestore/
├── decks/
│   ├── {deckId}/
│   │   ├── localId: string
│   │   ├── title: string
│   │   ├── descriptionText: string?
│   │   ├── colorHex: string
│   │   ├── iconName: string?
│   │   ├── imageURL: string?
│   │   ├── authorId: string
│   │   ├── authorName: string?
│   │   ├── isPublic: boolean
│   │   ├── downloadCount: number
│   │   ├── likeCount: number
│   │   ├── likedByUserIds: string[]
│   │   ├── tags: string[]
│   │   ├── cardCount: number
│   │   ├── createdAt: timestamp
│   │   └── updatedAt: timestamp
│
├── cards/
│   ├── {cardId}/
│   │   ├── localId: string
│   │   ├── deckFirebaseId: string
│   │   ├── title: string
│   │   ├── frontContent: string
│   │   ├── backContent: string
│   │   ├── imageURL: string?
│   │   ├── isQuizCard: boolean
│   │   ├── quizOptions: string[]
│   │   ├── correctAnswerIndex: number
│   │   ├── createdAt: timestamp
│   │   └── updatedAt: timestamp
│
└── users/
    └── {userId}/
        ├── email: string
        ├── displayName: string?
        ├── photoURL: string?
        ├── createdAt: timestamp
        └── updatedAt: timestamp
```

### Authentication

Firebase Authentication with:
- Email/Password sign up and sign in
- Sign out functionality
- User profile management

---

## Navigation

Uses `NavigationStack` with programmatic navigation:

```swift
enum Route: Hashable {
    case deckList
    case deckDetail(Deck)
    case deckEditor(Deck?)
    case cardEditor(Card?, Deck)
    case studySession(Deck)
    case settings
    case marketplace
    case profile
}

class AppRouter {
    var navigationPath = NavigationPath()

    func navigate(to route: Route) {
        navigationPath.append(route)
    }

    func goBack() {
        navigationPath.removeLast()
    }
}
```

---

## Requirements

- iOS 18.0+
- Xcode 16.0+
- Swift 5.9+

### Dependencies

- **Firebase** (via SPM)
  - FirebaseAuth
  - FirebaseFirestore

---

## Setup

1. Clone the repository
2. Open `Flashy.xcodeproj` in Xcode
3. Add your `GoogleService-Info.plist` from Firebase Console
4. Build and run

### Firebase Configuration

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable Authentication (Email/Password)
3. Create a Firestore database
4. Download `GoogleService-Info.plist` and add to the project
5. Configure Firestore security rules as needed

---

## Future Enhancements

- [ ] Spaced repetition algorithm
- [ ] Study statistics and streaks
- [ ] Card image support via Firebase Storage
- [ ] Social features (follow users, comments)
- [ ] Deck categories
- [ ] Import/export functionality
- [ ] Apple Sign In
- [ ] Push notifications for study reminders
- [ ] iPad support with split view
- [ ] macOS Catalyst support

---

## License

MIT License

---

## Author

Alexandre Laborde - 2026
