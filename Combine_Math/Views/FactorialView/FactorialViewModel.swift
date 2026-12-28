//
//  FactorialViewModel.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Foundation
import Observation
import Combine


// Service layer provides a single entry point for factorial calculations.
// It hides the Publisher implementation from the ViewModel.
// If the calculation algorithm changes in the future,
// the ViewModel won't need to be modified.
@Observable
final class FactorialViewModel {

    static let maxNumber = 100

    var input: String = "100"
    private(set) var errorMessage: String?

    private(set) var factorial: String = "—"
    private(set) var digitSum: String = "—"
    
    // Service and subscriptions are implementation details,
    // so changes to them should not trigger SwiftUI view updates.
    @ObservationIgnored
    private let service: FactorialService

    @ObservationIgnored
    private var cancellables = Set<AnyCancellable>()

    init(service: FactorialService = FactorialService()) {
        self.service = service
    }

    // Service and subscriptions are implementation details,
    // so changes to them should not trigger SwiftUI view updates.
    func calculate() {
        cancellables.removeAll()

        // Clear the previous result so it never stays next to invalid input.
        factorial = "—"
        digitSum = "—"

        errorMessage = nil

        guard let number = Int(input), (0...Self.maxNumber).contains(number) else {
            errorMessage = "Enter a number from 0 to \(Self.maxNumber)"
            return
        }

        service.calculate(upTo: number)
            // Only N! is displayed, so skip the intermediate values.
            .last()
            .sink(
                receiveCompletion: { completion in
                    switch completion {
                    case .finished:
                        break

                    case .failure:
                        break
                    }
                },
                receiveValue: { [weak self] value in
                    guard let self else { return }
                    factorial = value.value
                    digitSum = String(
                        value.value.reduce(0) {
                            $0 + (Int(String($1)) ?? 0)
                        }
                    )
                }
            )
            .store(in: &cancellables)
    }
}
