//
//  FlashyApp.swift
//  Flashy
//
//  Created by Alexandre Laborde on 21/01/2026.
//

import SwiftUI
import SwiftData

@main
struct FlashyApp: App {
    @State private var container = DependencyContainer()
    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.dependencyContainer, container)
                .environment(\.appRouter, router)
                .modelContainer(container.modelContainer)
        }
    }
}
