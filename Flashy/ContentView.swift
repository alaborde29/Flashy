//
//  ContentView.swift
//  Flashy
//
//  Created by Alexandre Laborde on 21/01/2026.
//

import SwiftUI

enum AppTab: String, CaseIterable {
    case myDecks = "My Decks"
    case marketplace = "Discover"
    case profile = "Profile"

    var icon: String {
        switch self {
        case .myDecks: return "rectangle.stack"
        case .marketplace: return "globe.americas"
        case .profile: return "person.circle"
        }
    }
}

struct ContentView: View {
    @Environment(\.dependencyContainer) private var container
    @Environment(\.appRouter) private var router

    @State private var selectedTab: AppTab = .myDecks

    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            tabContent
                .ignoresSafeArea(.keyboard)

            // Custom floating tab bar
            CustomTabBar(selectedTab: $selectedTab)
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .myDecks:
            myDecksTab
        case .marketplace:
            marketplaceTab
        case .profile:
            profileTab
        }
    }

    private var myDecksTab: some View {
        NavigationStack(path: Binding(
            get: { router?.navigationPath ?? NavigationPath() },
            set: { router?.navigationPath = $0 }
        )) {
            DeckListView()
                .navigationDestination(for: Route.self) { route in
                    destinationView(for: route)
                }
        }
    }

    private var marketplaceTab: some View {
        NavigationStack {
            MarketplaceView()
        }
    }

    @ViewBuilder
    private var profileTab: some View {
        if let authService = container?.firebaseAuthService {
            if authService.isAuthenticated {
                NavigationStack {
                    ProfileView(authService: authService)
                }
            } else {
                AuthView(authService: authService)
            }
        } else {
            ZStack {
                AppTheme.background
                    .ignoresSafeArea()
                LoadingView()
            }
        }
    }

    @ViewBuilder
    private func destinationView(for route: Route) -> some View {
        switch route {
        case .deckList:
            DeckListView()
        case .deckDetail(let deck):
            DeckDetailView(deck: deck)
        case .deckEditor(let deck):
            DeckEditorView(deck: deck)
        case .cardEditor(let card, let deck):
            CardEditorView(card: card, deck: deck)
        case .studySession(let deck):
            CardStudySessionView(deck: deck)
        case .settings:
            SettingsView()
        case .marketplace:
            MarketplaceView()
        case .profile:
            if let authService = container?.firebaseAuthService {
                ProfileView(authService: authService)
            }
        }
    }
}

#Preview {
    ContentView()
}
