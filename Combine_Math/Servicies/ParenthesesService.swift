//
//  ParenthesesService.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Combine
import Foundation

enum ParenthesesError: Error {
    case invalidInput
}

struct ParenthesesInput {
    let sequence: String
    let pairs: String
}

struct ParenthesesResult {
    let sequence: String
    let pairs: Int
    let count: String
}

// Provides a reusable entry point for parentheses calculations.
// Keeps ViewModel independent from the concrete Publisher implementation.
final class ParenthesesService {

    func calculate(input: ParenthesesInput) -> ParenthesesPublisher {
        ParenthesesPublisher(input: input)
    }
}

// Publisher encapsulates the parentheses calculation logic.
// It can be reused by any subscriber without depending on the UI.
struct ParenthesesPublisher: Publisher {
    typealias Output = ParenthesesResult
    typealias Failure = ParenthesesError

    let input: ParenthesesInput

    func receive<S>(subscriber: S)
    where S: Subscriber,
          S.Input == ParenthesesResult,
          S.Failure == ParenthesesError {

        let subscription = ParenthesesSubscription(
            subscriber: subscriber,
            input: input
        )

        subscriber.receive(subscription: subscription)
    }
}

private final class ParenthesesSubscription<S: Subscriber>: Subscription
where S.Input == ParenthesesResult,
      S.Failure == ParenthesesError {
    
    private var subscriber: S?
    private let input: ParenthesesInput
    
    init(subscriber: S, input: ParenthesesInput) {
        self.subscriber = subscriber
        self.input = input
    }
    
    func request(_ demand: Subscribers.Demand) {
        guard demand > .none, let subscriber else {
            return
        }
        
        guard let pairs = Int(input.pairs), pairs > 0 else {
            subscriber.receive(completion: .failure(.invalidInput))
            self.subscriber = nil
            return
        }
        
        let filtered = input.sequence.filter {
            $0 == "(" || $0 == ")"
        }
        
        let count = calculateCatalanNumber(for: pairs)
        
        let result = ParenthesesResult(
            sequence: String(filtered),
            pairs: pairs,
            count: count
        )
        
        _ = subscriber.receive(result)
        subscriber.receive(completion: .finished)
        
        self.subscriber = nil
    }
    
    // Calculates the Catalan number using dynamic programming.
    // Reporting overflow prevents incorrect results for large inputs.
    private func calculateCatalanNumber(for pairs: Int) -> String {
        var catalan = BigUInt(1)
        
        for n in 1...pairs {
            // C(n) = C(n-1) * 2 * (2n - 1) / (n + 1)
            //
            // Each division produces an exact integer.
            catalan.multiply(by: 2)
            catalan.multiply(by: UInt64(n) * 2 - 1)
            catalan.divide(by: UInt64(n) + 1)
        }
        
        return catalan.description
    }
    
    func cancel() {
        subscriber = nil
    }
}
