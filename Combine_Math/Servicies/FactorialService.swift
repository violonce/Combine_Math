//
//  FactorialService.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Combine
import Foundation

enum FactorialError: Error {
    case invalidInput
}

struct FactorialValue {
    let number: Int
    let value: String
}

// Service layer provides a single entry point for factorial calculations.
// It hides the Publisher implementation from the ViewModel.
// If the calculation algorithm changes in the future,
// the ViewModel won't need to be modified.
final class FactorialService {

    // Workaround for swiftlang/swift#87316: an isolated deinit crashes XCTest on iOS 26.2.
    nonisolated deinit {}

    // Create a publisher for factorial calculation.
    func calculate(upTo number: Int) -> FactorialPublisher {
        FactorialPublisher(maxNumber: number)
    }
}

// A dedicated Publisher encapsulates the factorial calculation process.
// This keeps the calculation logic independent from the UI and ViewModel,
// making it reusable in other parts of the application.
struct FactorialPublisher: Publisher {

    typealias Output = FactorialValue
    typealias Failure = FactorialError

    let maxNumber: Int

    func receive<S>(subscriber: S)
    where S: Subscriber,
          FactorialError == S.Failure,
          FactorialValue == S.Input {

        guard maxNumber >= 0 else {
            subscriber.receive(subscription: Subscriptions.empty)
            subscriber.receive(completion: .failure(.invalidInput))
            return
        }

        let subscription = FactorialSubscription(
            subscriber: subscriber,
            maxNumber: maxNumber
        )

        subscriber.receive(subscription: subscription)
    }
}

// Subscription manages the calculation lifecycle and respects Combine's demand mechanism.
// Keeping this logic separate allows the Publisher to control value delivery
// without depending on how the received values are consumed.
final class FactorialSubscription<S: Subscriber>: Subscription
where S.Input == FactorialValue,
      S.Failure == FactorialError {

    // Workaround for swiftlang/swift#87316: an isolated deinit crashes XCTest on iOS 26.2.
    nonisolated deinit {}

    private var subscriber: S?
    private let maxNumber: Int

    private var nextNumber = 0
    private var digits = [1]

    private var demand: Subscribers.Demand = .none
    private var isProcessing = false

    init(subscriber: S, maxNumber: Int) {
        self.subscriber = subscriber
        self.maxNumber = maxNumber
    }

    // Process requested values while respecting the subscriber's demand.
    func request(_ newDemand: Subscribers.Demand) {
        guard newDemand > .none else { return }

        demand += newDemand

        guard !isProcessing else { return }

        isProcessing = true

        while demand > .none, let subscriber {
            demand -= .max(1)

            let value = FactorialValue(
                number: nextNumber,
                value: digits.reversed().map(String.init).joined()
            )

            demand += subscriber.receive(value)

            if nextNumber == maxNumber {
                self.subscriber?.receive(completion: .finished)
                self.subscriber = nil
                break
            }

            nextNumber += 1
            multiply(by: nextNumber)
        }

        isProcessing = false
    }

    // Performs multiplication on the digit array instead of using Int,
    // allowing the calculation of factorials that exceed Int's numeric range.
    private func multiply(by number: Int) {
        var carry: UInt64 = 0
        let multiplier = UInt64(number)

        for index in digits.indices {
            let product = UInt64(digits[index]) * multiplier + carry

            digits[index] = Int(product % 10)
            carry = product / 10
        }

        while carry > 0 {
            digits.append(Int(carry % 10))
            carry /= 10
        }
    }

    // Release the subscriber and stop further value delivery.
    func cancel() {
        subscriber = nil
    }
}
