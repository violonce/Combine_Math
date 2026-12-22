//
//  Untitled.swift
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

    var parenthesesSequence = "" {
        didSet {
            sendInput()
        }
    }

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
                sequence: parenthesesSequence,
                pairs: pairsInput
            )
        )
    }

    private func setupBindings() {
        inputSubject
            .debounce(
                for: .seconds(3),
                scheduler: DispatchQueue.main
            )
            .map { [service] input in
                service.calculate(input: input)
                    .catch { _ in
                        Just(
                            ParenthesesResult(
                                sequence: input.sequence.filter {
                                    $0 == "(" || $0 == ")"
                                },
                                pairs: 0,
                                count: "0"
                            )
                        )
                    }
                    .eraseToAnyPublisher()
            }
            .switchToLatest()
            .sink { [weak self] value in
                guard let self else { return }

                if value.pairs == 0 {
                    pairsInput = "0"
                }

                result = value.count
            }
            .store(in: &cancellables)
    }
}
