//
//  SequencesViewModel.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Foundation
import Combine
import Observation

// Manages input state, debounce and result presentation.
// Delegates input processing and calculations to the service.
@Observable
final class SequencesViewModel {

    // Workaround for swiftlang/swift#87316: an isolated deinit crashes XCTest on iOS 26.2.
    nonisolated deinit {}

    var pairsInput = "" {
        didSet {
            sendInput()
        }
    }

    private(set) var result = "—"

    @ObservationIgnored
    private let service: ParenthesesService

    @ObservationIgnored
    private let inputSubject = PassthroughSubject<ParenthesesInput, Never>()

    @ObservationIgnored
    private var cancellables = Set<AnyCancellable>()

    init(service: ParenthesesService = ParenthesesService()) {
        self.service = service
        setupBindings()
    }

    private func sendInput() {
        inputSubject.send(
            ParenthesesInput(
                pairs: pairsInput
            )
        )
    }

    private func setupBindings() {
        inputSubject
            .debounce(
                for: .seconds(2),
                scheduler: DispatchQueue.main
            )
            .map { [service] input in
                service.calculate(input: input)
                    .map { Optional($0.count) }
                    // Invalid or empty input produces no result.
                    .replaceError(with: nil)
            }
            .switchToLatest()
            .sink { [weak self] count in
                // Never write back into pairsInput: it would restart the pipeline.
                self?.result = count ?? "—"
            }
            .store(in: &cancellables)
    }
}
