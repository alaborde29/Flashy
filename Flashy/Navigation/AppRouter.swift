import Foundation
import SwiftUI

enum Route: Hashable {
    case deckList
    case deckDetail(Deck)
    case deckEditor(Deck?)
    case cardEditor(Card?, Deck)
    case studySession(Deck)
    case settings
    case marketplace
    case profile

    func hash(into hasher: inout Hasher) {
        switch self {
        case .deckList:
            hasher.combine("deckList")
        case .deckDetail(let deck):
            hasher.combine("deckDetail")
            hasher.combine(deck.id)
        case .deckEditor(let deck):
            hasher.combine("deckEditor")
            hasher.combine(deck?.id)
        case .cardEditor(let card, let deck):
            hasher.combine("cardEditor")
            hasher.combine(card?.id)
            hasher.combine(deck.id)
        case .studySession(let deck):
            hasher.combine("studySession")
            hasher.combine(deck.id)
        case .settings:
            hasher.combine("settings")
        case .marketplace:
            hasher.combine("marketplace")
        case .profile:
            hasher.combine("profile")
        }
    }

    static func == (lhs: Route, rhs: Route) -> Bool {
        switch (lhs, rhs) {
        case (.deckList, .deckList):
            return true
        case (.deckDetail(let lDeck), .deckDetail(let rDeck)):
            return lDeck.id == rDeck.id
        case (.deckEditor(let lDeck), .deckEditor(let rDeck)):
            return lDeck?.id == rDeck?.id
        case (.cardEditor(let lCard, let lDeck), .cardEditor(let rCard, let rDeck)):
            return lCard?.id == rCard?.id && lDeck.id == rDeck.id
        case (.studySession(let lDeck), .studySession(let rDeck)):
            return lDeck.id == rDeck.id
        case (.settings, .settings):
            return true
        case (.marketplace, .marketplace):
            return true
        case (.profile, .profile):
            return true
        default:
            return false
        }
    }
}

@MainActor
@Observable
final class AppRouter {
    var navigationPath = NavigationPath()
    var presentedSheet: Route?
    var presentedFullScreenCover: Route?

    func navigate(to route: Route) {
        navigationPath.append(route)
    }

    func navigateBack() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    func navigateToRoot() {
        navigationPath = NavigationPath()
    }

    func present(_ route: Route, asFullScreen: Bool = false) {
        if asFullScreen {
            presentedFullScreenCover = route
        } else {
            presentedSheet = route
        }
    }

    func dismissSheet() {
        presentedSheet = nil
    }

    func dismissFullScreenCover() {
        presentedFullScreenCover = nil
    }
}

private struct AppRouterKey: EnvironmentKey {
    static let defaultValue: AppRouter? = nil
}

extension EnvironmentValues {
    var appRouter: AppRouter? {
        get { self[AppRouterKey.self] }
        set { self[AppRouterKey.self] = newValue }
    }
}
