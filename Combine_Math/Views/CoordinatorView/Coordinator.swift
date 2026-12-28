//
//  Coordinator.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import SwiftUI
import Combine

enum AppScreen: Hashable {
    case sequences
    case cities
    case factorial
}

final class Coordinator: ObservableObject {

    // Workaround for swiftlang/swift#87316: an isolated deinit crashes XCTest on iOS 26.2.
    nonisolated deinit {}

    @Published var path = NavigationPath()

    // Navigate to the selected screen.
    func show(_ screen: AppScreen) {
        path.append(screen)
    }

    // Return to the previous screen.
    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    // Return to the root screen.
    func popToRoot() {
        path = NavigationPath()
    }
}
