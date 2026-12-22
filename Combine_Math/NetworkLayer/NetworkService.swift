//
//  NetworkService.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//


import Foundation
import Combine

// Centralizes network requests and provides a single entry point
// for replacing mock responses with real API calls.
import Foundation
import Combine

// Simulates remote data loading and centralizes network access.
final class NetworkManager {

    static let shared = NetworkManager()

    private init() {}

    func loadCities() -> AnyPublisher<[City], Never> {
        Just(MockCities.response)
            .delay(
                for: .seconds(1.5),
                scheduler: DispatchQueue.main
            )
            .eraseToAnyPublisher()
    }
}


struct PathRequest: Hashable {
    let source: String
    let destination: String
}

// Provides mock server responses for local development and testing.
enum MockCities {

    static let response: [City] = [
        City(
            name: "gdansk",
            connections: [
                Connection(destination: "bydgoszcz", cost: 1),
                Connection(destination: "torun", cost: 3)
            ]
        ),
        City(
            name: "bydgoszcz",
            connections: [
                Connection(destination: "gdansk", cost: 1),
                Connection(destination: "torun", cost: 1),
                Connection(destination: "warszawa", cost: 4)
            ]
        ),
        City(
            name: "torun",
            connections: [
                Connection(destination: "gdansk", cost: 3),
                Connection(destination: "bydgoszcz", cost: 1),
                Connection(destination: "warszawa", cost: 1)
            ]
        ),
        City(
            name: "warszawa",
            connections: [
                Connection(destination: "bydgoszcz", cost: 4),
                Connection(destination: "torun", cost: 1)
            ]
        )
    ]
}
