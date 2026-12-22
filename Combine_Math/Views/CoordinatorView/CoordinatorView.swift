//
//  CoordinatorView.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import SwiftUI

struct CoordinatorView: View {

    @StateObject private var coordinator = Coordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            StartView()
                .navigationDestination(for: AppScreen.self) { screen in
                    switch screen {
                    case .sequences:
                        SequencesView()
                    case .cities:
                        CitiesView()
                    case .factorial:
                        FactorialView()
                    }
                }
        }
        .environmentObject(coordinator)
    }
}
