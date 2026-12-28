//
//  CitiesViewModel.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Foundation
import Combine
import Observation

// Manages city data, user selections and shortest-path presentation state.
@Observable
final class CitiesViewModel {

    // Workaround for swiftlang/swift#87316: an isolated deinit crashes XCTest on iOS 26.2.
    nonisolated deinit {}

    enum LoadingState {
        case idle
        case loading
        case loaded
    }

    private(set) var cities: [City] = []
    private(set) var loadingState: LoadingState = .idle

    var selectedSource = "" {
        didSet { resetResult() }
    }
    var selectedDestination = "" {
        didSet { resetResult() }
    }

    private(set) var pathResult = "—"
    private(set) var errorMessage: String?

    @ObservationIgnored
    private let networkManager: NetworkManager

    @ObservationIgnored
    private let service: CitiesService

    @ObservationIgnored
    private var cancellables = Set<AnyCancellable>()

    init(
        networkManager: NetworkManager = .shared,
        service: CitiesService = CitiesService()
    ) {
        self.networkManager = networkManager
        self.service = service
    }

    func loadCities() {
        guard loadingState == .idle else { return }

        loadingState = .loading

        networkManager.loadCities()
            .sink { [weak self] cities in
                guard let self else { return }

                self.cities = cities
                self.selectedSource = cities.first?.name ?? ""
                self.selectedDestination = cities.last?.name ?? ""
                self.loadingState = .loaded
            }
            .store(in: &cancellables)
    }

    // Clears the result that belongs to a previous request.
    private func resetResult() {
        errorMessage = nil
        pathResult = "—"
    }

    func findShortestPath() {
        guard !selectedSource.isEmpty,
              !selectedDestination.isEmpty else {
            return
        }

        resetResult()

        let request = PathRequest(
            source: selectedSource,
            destination: selectedDestination
        )

        service.findShortestPath(
            cities: cities,
            request: request
        )
        .sink(
            receiveCompletion: { [weak self] completion in
                guard let self else { return }

                if case .failure(let error) = completion {
                    switch error {
                    case .cityNotFound:
                        errorMessage = "City not found"
                    case .pathNotFound:
                        errorMessage = "No available route"
                    }
                }
            },
            receiveValue: { [weak self] result in
                self?.pathResult = String(result.cost)
            }
        )
        .store(in: &cancellables)
    }
}
