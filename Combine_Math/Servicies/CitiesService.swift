//
//  CitiesService.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Combine
import Foundation

// Represents the result of a shortest-path calculation.
struct PathResult {
    let source: String
    let destination: String
    let cost: Int
}

enum ShortestPathError: Error {
    case cityNotFound
    case pathNotFound
}

// Provides reusable shortest-path calculations through a custom Publisher.
final class CitiesService {

    // Workaround for swiftlang/swift#87316: an isolated deinit crashes XCTest on iOS 26.2.
    nonisolated deinit {}

    func findShortestPath(
        cities: [City],
        request: PathRequest
    ) -> ShortestPathPublisher {
        ShortestPathPublisher(
            cities: cities,
            request: request
        )
    }
}

// Performs shortest-path calculations independently of the UI.
// Uses Dijkstra's algorithm with a min-heap for efficient city selection.
struct ShortestPathPublisher: Publisher {
    typealias Output = PathResult
    typealias Failure = ShortestPathError

    let cities: [City]
    let request: PathRequest

    func receive<S>(subscriber: S)
    where S: Subscriber,
          S.Input == PathResult,
          S.Failure == ShortestPathError {

        let subscription = ShortestPathSubscription(
            subscriber: subscriber,
            cities: cities,
            request: request
        )

        subscriber.receive(subscription: subscription)
    }
}

private final class ShortestPathSubscription<S: Subscriber>: Subscription
where S.Input == PathResult,
      S.Failure == ShortestPathError {

    // Workaround for swiftlang/swift#87316: an isolated deinit crashes XCTest on iOS 26.2.
    nonisolated deinit {}

    private var subscriber: S?
    private let cities: [City]
    private let request: PathRequest

    init(
        subscriber: S,
        cities: [City],
        request: PathRequest
    ) {
        self.subscriber = subscriber
        self.cities = cities
        self.request = request
    }

    func request(_ demand: Subscribers.Demand) {
        guard demand > .none, let subscriber else { return }

        switch calculateShortestPath() {
        case .success(let result):
            _ = subscriber.receive(result)
            subscriber.receive(completion: .finished)

        case .failure(let error):
            subscriber.receive(completion: .failure(error))
        }

        self.subscriber = nil
    }

    func cancel() {
        subscriber = nil
    }

    // Calculates the shortest path using Dijkstra's algorithm and a binary min-heap.
    private func calculateShortestPath() -> Result<PathResult, ShortestPathError> {

        // Maps each city name to its array index for constant-time lookup.
        let cityIndices = Dictionary(
            uniqueKeysWithValues: cities.enumerated().map {
                ($0.element.name, $0.offset)
            }
        )

        guard let sourceIndex = cityIndices[request.source],
              let destinationIndex = cityIndices[request.destination] else {
            return .failure(.cityNotFound)
        }

        // Stores the shortest known distance from the source to each city.
        var distances = [Int](
            repeating: Int.max,
            count: cities.count
        )

        // Tracks cities whose shortest distances have been finalized.
        var visited = [Bool](
            repeating: false,
            count: cities.count
        )

        // The source city is the starting point with a cost of zero.
        distances[sourceIndex] = 0

        var heap = MinHeap()
        heap.insert(
            QueueNode(cityIndex: sourceIndex, cost: 0)
        )

        // Always processes the city with the lowest available path cost.
        while let current = heap.removeMinimum() {

            let currentIndex = current.cityIndex

            // Skip already processed cities and outdated heap entries.
            guard !visited[currentIndex],
                  current.cost == distances[currentIndex] else {
                continue
            }

            // The destination's shortest distance is finalized.
            if currentIndex == destinationIndex {
                return .success(
                    PathResult(
                        source: request.source,
                        destination: request.destination,
                        cost: current.cost
                    )
                )
            }

            visited[currentIndex] = true

            // Checks every neighbour of the current city.
            for connection in cities[currentIndex].connections {

                // Converts the neighbour's name into its array index.
                guard let neighbourIndex = cityIndices[connection.destination] else {
                    continue
                }

                // Process only cities whose shortest distance is not finalized.
                guard !visited[neighbourIndex] else {
                    continue
                }

                // Calculates the cost of reaching the neighbour through the current city.
                let newCost = current.cost + connection.cost

                // Updates the distance only if a shorter route has been found.
                if newCost < distances[neighbourIndex] {
                    distances[neighbourIndex] = newCost

                    heap.insert(
                        QueueNode(
                            cityIndex: neighbourIndex,
                            cost: newCost
                        )
                    )
                }
            }
        }

        // The destination cannot be reached from the source.
        return .failure(.pathNotFound)
    }
}
